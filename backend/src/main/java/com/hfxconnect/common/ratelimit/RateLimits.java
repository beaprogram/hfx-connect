package com.hfxconnect.common.ratelimit;

import java.time.Duration;
import java.util.Locale;
import java.util.UUID;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Component;

/**
 * The application's limits, in one place.
 *
 * <p>Keys are an email address, an account or one shared bucket, never a client IP address. Behind the hosting
 * provider's proxies the client address arrives in a header that the client can also write, so a limit keyed on
 * it could be avoided by changing that header.
 */
@Component
public class RateLimits {

	private final RequestRateLimiter limiter;
	private final int loginPerEmail;
	private final Duration loginWindow;
	private final int registrationsPerHour;
	private final int contributionsPerUserPerHour;

	public RateLimits(
			RequestRateLimiter limiter,
			@Value("${app.rate-limit.login-per-email:10}") int loginPerEmail,
			@Value("${app.rate-limit.login-window-minutes:15}") long loginWindowMinutes,
			@Value("${app.rate-limit.registrations-per-hour:30}") int registrationsPerHour,
			@Value("${app.rate-limit.contributions-per-user-per-hour:20}") int contributionsPerUserPerHour) {
		this.limiter = limiter;
		this.loginPerEmail = loginPerEmail;
		this.loginWindow = Duration.ofMinutes(loginWindowMinutes);
		this.registrationsPerHour = registrationsPerHour;
		this.contributionsPerUserPerHour = contributionsPerUserPerHour;
	}

	/** Slows password guessing against one account, whichever addresses the guesses come from. */
	public void beforeLogin(String email) {
		String key = email == null ? "" : email.strip().toLowerCase(Locale.ROOT);
		limiter.acquire("login:" + key, loginPerEmail, loginWindow);
	}

	/** One shared ceiling, so scripted sign-ups cannot fill the database. */
	public void beforeRegistration() {
		limiter.acquire("register", registrationsPerHour, Duration.ofHours(1));
	}

	/** Submissions and correction reports together, per account. */
	public void beforeContribution(UUID userId) {
		limiter.acquire("contribution:" + userId, contributionsPerUserPerHour, Duration.ofHours(1));
	}

}
