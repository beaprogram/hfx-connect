package com.hfxconnect.common.ratelimit;

import java.time.Clock;
import java.time.Duration;
import java.time.Instant;
import java.util.concurrent.ConcurrentHashMap;
import java.util.concurrent.ConcurrentMap;
import org.springframework.stereotype.Component;

/**
 * Fixed-window counters kept in this process's memory.
 *
 * <p>This protects one backend instance, which is what the public demo runs. Counters reset on restart and are
 * not shared between instances, so a deployment with several instances needs a shared store instead. See
 * ADR-008's limitations section.
 */
@Component
public class RequestRateLimiter {

	/** Expired windows are swept once the map grows past this, so memory stays bounded. */
	static final int SWEEP_THRESHOLD = 10_000;

	private final Clock clock;
	private final ConcurrentMap<String, Window> windows = new ConcurrentHashMap<>();

	public RequestRateLimiter(Clock clock) {
		this.clock = clock;
	}

	/**
	 * Counts one attempt for {@code key} and refuses it if the key has already used {@code limit} attempts in
	 * the current window.
	 *
	 * @throws RateLimitExceededException when the limit is reached, carrying the seconds until the window ends
	 */
	public void acquire(String key, int limit, Duration window) {
		Instant now = clock.instant();
		if (windows.size() > SWEEP_THRESHOLD) {
			windows.values().removeIf(w -> !now.isBefore(w.endsAt()));
		}
		Window updated = windows.compute(key, (k, current) -> current == null || !now.isBefore(current.endsAt())
				? new Window(now.plus(window), 1)
				: new Window(current.endsAt(), current.count() + 1));
		if (updated.count() > limit) {
			long seconds = Math.max(1, Duration.between(now, updated.endsAt()).toSeconds());
			throw new RateLimitExceededException(seconds);
		}
	}

	int trackedKeys() {
		return windows.size();
	}

	private record Window(Instant endsAt, int count) {
	}

}
