package com.hfxconnect.common.ratelimit;

import com.hfxconnect.common.error.ApiException;
import org.springframework.http.HttpStatus;

/** Answered with {@code 429 Too Many Requests} and a {@code Retry-After} header. */
public class RateLimitExceededException extends ApiException {

	private final long retryAfterSeconds;

	public RateLimitExceededException(long retryAfterSeconds) {
		super(HttpStatus.TOO_MANY_REQUESTS, "RATE_LIMITED", "Too many requests. Try again later.");
		this.retryAfterSeconds = retryAfterSeconds;
	}

	public long getRetryAfterSeconds() {
		return retryAfterSeconds;
	}

}
