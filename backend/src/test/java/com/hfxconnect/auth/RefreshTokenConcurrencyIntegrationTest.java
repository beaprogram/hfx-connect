package com.hfxconnect.auth;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;

import com.hfxconnect.AbstractPostgresIntegrationTest;
import com.hfxconnect.user.Role;
import com.hfxconnect.user.TestUserFactory;
import com.hfxconnect.user.User;
import com.hfxconnect.user.UserRepository;
import java.time.Duration;
import java.time.Instant;
import java.util.ArrayList;
import java.util.List;
import java.util.UUID;
import java.util.concurrent.ExecutionException;
import java.util.concurrent.ExecutorService;
import java.util.concurrent.Executors;
import java.util.concurrent.Future;
import java.util.concurrent.TimeUnit;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.transaction.PlatformTransactionManager;
import org.springframework.transaction.support.TransactionTemplate;

/**
 * Refresh-token rotation under real concurrency. Deliberately not {@code @Transactional}: each refresh must
 * run and commit in its own transaction, as it does in production.
 *
 * <p>The race is forced, not hoped for. The test holds a lock on the session row until both refresh requests
 * are waiting behind it, then lets them go at once.
 */
class RefreshTokenConcurrencyIntegrationTest extends AbstractPostgresIntegrationTest {

	@Autowired
	private RefreshService refreshService;

	@Autowired
	private RefreshSessionService refreshSessionService;

	@Autowired
	private LogoutService logoutService;

	@Autowired
	private UserRepository userRepository;

	@Autowired
	private PlatformTransactionManager transactionManager;

	@Autowired
	private JdbcTemplate jdbc;

	@Test
	void twoSimultaneousRefreshesWithOneTokenNeverLeaveTwoLiveSessions() throws Exception {
		String token = refreshSessionService.issueNewSession(newActiveUser()).rawToken();
		UUID familyId = familyOf(token);

		List<Object> outcomes = new ArrayList<>();
		try (ExecutorService executor = Executors.newFixedThreadPool(2)) {
			List<Future<AuthSessionResult>> requests = new TransactionTemplate(transactionManager).execute(status -> {
				jdbc.queryForObject("SELECT id FROM refresh_sessions WHERE token_hash = ? FOR UPDATE",
						UUID.class, RefreshTokenGenerator.hash(token));
				List<Future<AuthSessionResult>> started = List.of(
						executor.submit(() -> refreshService.refresh(token)),
						executor.submit(() -> refreshService.refresh(token)));
				awaitWaitingTransactions(2);
				return started;
			});
			for (Future<AuthSessionResult> request : requests) {
				try {
					outcomes.add(request.get(10, TimeUnit.SECONDS));
				} catch (ExecutionException failure) {
					outcomes.add(failure.getCause());
				}
			}
		}

		assertThat(outcomes).filteredOn(AuthSessionResult.class::isInstance).hasSize(1);
		assertThat(outcomes).filteredOn(RefreshTokenReusedException.class::isInstance).hasSize(1);
		// The loser presented a token that had just been rotated, which is indistinguishable from replay, so
		// the whole family is revoked: the winner's new session included.
		assertThat(activeSessionsIn(familyId)).isZero();
	}

	@Test
	void anOrdinaryRefreshStillRotatesAndTheNewTokenKeepsWorking() {
		String first = refreshSessionService.issueNewSession(newActiveUser()).rawToken();

		String second = refreshService.refresh(first).rawRefreshToken();
		String third = refreshService.refresh(second).rawRefreshToken();

		assertThat(third).isNotEqualTo(second).isNotEqualTo(first);
		assertThat(activeSessionsIn(familyOf(third))).isEqualTo(1);
	}

	@Test
	void logoutWithAnEarlierTokenFromTheSameSignInEndsTheWholeSignIn() {
		String first = refreshSessionService.issueNewSession(newActiveUser()).rawToken();
		String current = refreshService.refresh(first).rawRefreshToken();

		logoutService.logout(first);

		assertThat(activeSessionsIn(familyOf(current))).isZero();
		assertThatThrownBy(() -> refreshService.refresh(current)).isInstanceOf(RefreshTokenReusedException.class);
	}

	private User newActiveUser() {
		return userRepository.saveAndFlush(TestUserFactory.withRole(Role.USER));
	}

	private UUID familyOf(String rawToken) {
		return jdbc.queryForObject("SELECT family_id FROM refresh_sessions WHERE token_hash = ?",
				UUID.class, RefreshTokenGenerator.hash(rawToken));
	}

	private int activeSessionsIn(UUID familyId) {
		Integer count = jdbc.queryForObject(
				"SELECT count(*) FROM refresh_sessions WHERE family_id = ? AND revoked_at IS NULL", Integer.class, familyId);
		return count == null ? 0 : count;
	}

	/** Waits until the given number of transactions are blocked on another transaction's lock. */
	private void awaitWaitingTransactions(int expected) {
		Instant deadline = Instant.now().plus(Duration.ofSeconds(10));
		while (Instant.now().isBefore(deadline)) {
			Integer waiting = jdbc.queryForObject(
					"SELECT count(*) FROM pg_locks WHERE locktype = 'transactionid' AND NOT granted", Integer.class);
			if (waiting != null && waiting >= expected) {
				return;
			}
			try {
				Thread.sleep(20);
			} catch (InterruptedException e) {
				Thread.currentThread().interrupt();
				throw new IllegalStateException(e);
			}
		}
		throw new AssertionError("Both refresh requests never reached the session row");
	}

}
