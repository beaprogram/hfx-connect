package com.hfxconnect.common.ratelimit;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatCode;
import static org.assertj.core.api.Assertions.assertThatThrownBy;

import java.time.Clock;
import java.time.Duration;
import java.time.Instant;
import java.time.ZoneId;
import java.time.ZoneOffset;
import org.junit.jupiter.api.Test;

class RequestRateLimiterTest {

	private final MovableClock clock = new MovableClock(Instant.parse("2026-12-21T12:00:00Z"));
	private final RequestRateLimiter limiter = new RequestRateLimiter(clock);

	@Test
	void allowsUpToTheLimitThenRefusesWithTheSecondsLeft() {
		limiter.acquire("login:a@example.org", 2, Duration.ofMinutes(15));
		limiter.acquire("login:a@example.org", 2, Duration.ofMinutes(15));
		clock.advance(Duration.ofMinutes(5));

		assertThatThrownBy(() -> limiter.acquire("login:a@example.org", 2, Duration.ofMinutes(15)))
				.isInstanceOfSatisfying(RateLimitExceededException.class,
						e -> assertThat(e.getRetryAfterSeconds()).isEqualTo(600));
	}

	@Test
	void keysAreCountedSeparately() {
		limiter.acquire("login:a@example.org", 1, Duration.ofMinutes(15));

		assertThatCode(() -> limiter.acquire("login:b@example.org", 1, Duration.ofMinutes(15))).doesNotThrowAnyException();
	}

	@Test
	void aNewWindowStartsAfterTheOldOneEnds() {
		limiter.acquire("register", 1, Duration.ofHours(1));
		clock.advance(Duration.ofHours(1));

		assertThatCode(() -> limiter.acquire("register", 1, Duration.ofHours(1))).doesNotThrowAnyException();
	}

	@Test
	void expiredWindowsAreSweptSoMemoryStaysBounded() {
		for (int i = 0; i <= RequestRateLimiter.SWEEP_THRESHOLD; i++) {
			limiter.acquire("login:user" + i + "@example.org", 10, Duration.ofMinutes(1));
		}
		clock.advance(Duration.ofMinutes(2));

		limiter.acquire("login:late@example.org", 10, Duration.ofMinutes(1));

		assertThat(limiter.trackedKeys()).isEqualTo(1);
	}

	private static final class MovableClock extends Clock {

		private Instant now;

		MovableClock(Instant now) {
			this.now = now;
		}

		void advance(Duration duration) {
			now = now.plus(duration);
		}

		@Override
		public ZoneId getZone() {
			return ZoneOffset.UTC;
		}

		@Override
		public Clock withZone(ZoneId zone) {
			return this;
		}

		@Override
		public Instant instant() {
			return now;
		}

	}

}
