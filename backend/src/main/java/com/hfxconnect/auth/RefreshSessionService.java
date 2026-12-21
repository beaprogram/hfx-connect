package com.hfxconnect.auth;

import com.hfxconnect.user.AccountStatus;
import com.hfxconnect.user.User;
import java.time.Duration;
import java.time.Instant;
import java.util.UUID;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Service;
import org.springframework.transaction.PlatformTransactionManager;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.transaction.support.TransactionTemplate;

/**
 * All refresh-session business logic: issuing new sessions, rotating them on
 * every successful refresh, detecting and responding to reuse, and
 * revocation (logout). See ADR-008 for the full rotation/reuse-detection
 * design; this class is where that design is actually implemented.
 */
@Service
public class RefreshSessionService {

	private final RefreshSessionRepository refreshSessionRepository;
	private final long refreshTokenTtlSeconds;
	private final TransactionTemplate ownTransaction;

	public RefreshSessionService(
			RefreshSessionRepository refreshSessionRepository,
			@Value("${app.jwt.refresh-token-ttl-seconds}") long refreshTokenTtlSeconds,
			PlatformTransactionManager transactionManager) {
		this.refreshSessionRepository = refreshSessionRepository;
		this.refreshTokenTtlSeconds = refreshTokenTtlSeconds;
		// REQUIRES_NEW: rotation commits on its own even if a caller is inside a transaction, so a caller's
		// rollback can never undo a revocation.
		this.ownTransaction = new TransactionTemplate(transactionManager);
		this.ownTransaction.setPropagationBehavior(TransactionTemplate.PROPAGATION_REQUIRES_NEW);
	}

	public record IssuedRefreshToken(String rawToken, Instant expiresAt) {
	}

	public record RotatedRefreshToken(String rawToken, Instant expiresAt, User user) {
	}

	/** A brand-new login: starts a new rotation family. */
	@Transactional
	public IssuedRefreshToken issueNewSession(User user) {
		UUID familyId = UUID.randomUUID();
		return createSession(user, familyId).issued();
	}

	/**
	 * The full refresh sequence: lock the presented token's session, validate it, and only if it is still
	 * valid revoke it and create its replacement in the same family. See ADR-008.
	 *
	 * <p>Everything happens in one transaction of its own that always commits, even when the refresh is
	 * refused, because two refusals write: reuse revokes the whole family, and an unavailable account consumes
	 * the token. The method therefore returns the refusal from the transaction and throws it only after the
	 * commit. Throwing inside would roll those writes back.
	 *
	 * <p>The row lock is what makes rotation atomic. A second request with the same token waits for the first
	 * to commit and then finds the session already rotated, which is reuse.
	 */
	public RotatedRefreshToken rotate(String presentedRawToken) {
		String tokenHash = RefreshTokenGenerator.hash(presentedRawToken);
		RotationOutcome outcome = ownTransaction.execute(status -> rotateLocked(tokenHash));
		if (outcome == null || outcome.refusal() != null) {
			throw outcome == null ? new InvalidRefreshTokenException() : outcome.refusal();
		}
		return outcome.rotated();
	}

	private RotationOutcome rotateLocked(String tokenHash) {
		RefreshSession session = refreshSessionRepository.findByTokenHashForUpdate(tokenHash).orElse(null);
		if (session == null) {
			return RotationOutcome.refused(new InvalidRefreshTokenException());
		}
		if (session.isRevoked()) {
			// Already rotated by an earlier refresh, revoked by a logout, or a replayed stolen token. They
			// cannot be told apart, so this token and every session descended from it stop working.
			refreshSessionRepository.revokeAllActiveInFamily(session.getFamilyId(), Instant.now());
			return RotationOutcome.refused(new RefreshTokenReusedException());
		}
		if (session.isExpired()) {
			return RotationOutcome.refused(new RefreshTokenExpiredException());
		}

		User user = session.getUser();
		if (user.getStatus() != AccountStatus.ACTIVE) {
			// Checked before rotation: an account suspended since its last refresh gets no new session, and the
			// presented token is consumed so it cannot be retried.
			session.revoke();
			return RotationOutcome.refused(new AccountUnavailableException());
		}

		session.markUsed();
		CreatedSession replacement = createSession(user, session.getFamilyId());
		session.replaceWith(replacement.entity().getId());
		return RotationOutcome.succeeded(
				new RotatedRefreshToken(replacement.issued().rawToken(), replacement.issued().expiresAt(), user));
	}

	private record RotationOutcome(RotatedRefreshToken rotated, RuntimeException refusal) {

		static RotationOutcome succeeded(RotatedRefreshToken rotated) {
			return new RotationOutcome(rotated, null);
		}

		static RotationOutcome refused(RuntimeException refusal) {
			return new RotationOutcome(null, refusal);
		}

	}

	/**
	 * Logout ends the whole sign-in, not just the presented session. The token may be a few rotations old,
	 * for example a cookie from before another tab refreshed, and revoking only that one would leave its
	 * descendants working. Safe and idempotent: a missing or unknown token does nothing and reveals nothing.
	 */
	@Transactional
	public void revokeByRawToken(String presentedRawToken) {
		if (presentedRawToken == null || presentedRawToken.isBlank()) {
			return;
		}
		String tokenHash = RefreshTokenGenerator.hash(presentedRawToken);
		refreshSessionRepository.findByTokenHashForUpdate(tokenHash).ifPresent(
				session -> refreshSessionRepository.revokeAllActiveInFamily(session.getFamilyId(), Instant.now()));
	}

	private record CreatedSession(IssuedRefreshToken issued, RefreshSession entity) {
	}

	private CreatedSession createSession(User user, UUID familyId) {
		String rawToken = RefreshTokenGenerator.generateRawToken();
		String tokenHash = RefreshTokenGenerator.hash(rawToken);
		Instant expiresAt = Instant.now().plus(Duration.ofSeconds(refreshTokenTtlSeconds));

		RefreshSession session = new RefreshSession(user, tokenHash, familyId, expiresAt);
		// saveAndFlush (not save): RefreshSession.id is a Hibernate-generated
		// UUID, same reasoning as User/CommunityResource — see ADR-007. The
		// assigned id is needed immediately by rotate() to link the
		// old session's replaced_by_session_id.
		refreshSessionRepository.saveAndFlush(session);

		return new CreatedSession(new IssuedRefreshToken(rawToken, expiresAt), session);
	}

}
