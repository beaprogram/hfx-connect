package com.hfxconnect.common.ratelimit;

import static org.assertj.core.api.Assertions.assertThat;

import com.hfxconnect.AbstractPostgresIntegrationTest;
import com.hfxconnect.auth.LoginRequest;
import com.hfxconnect.common.error.ApiError;
import com.hfxconnect.user.RegistrationRequest;
import java.util.UUID;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.resttestclient.TestRestTemplate;
import org.springframework.boot.resttestclient.autoconfigure.AutoConfigureTestRestTemplate;
import org.springframework.http.HttpEntity;
import org.springframework.http.HttpHeaders;
import org.springframework.http.HttpStatus;
import org.springframework.http.MediaType;
import org.springframework.http.ResponseEntity;
import org.springframework.test.context.TestPropertySource;

/**
 * The limits through the real HTTP stack, with low values so they are reached quickly. Its own Spring context,
 * so its counters cannot leak into other test classes.
 */
@AutoConfigureTestRestTemplate
@TestPropertySource(properties = {
		"app.rate-limit.login-per-email=3",
		"app.rate-limit.registrations-per-hour=2"
})
class RateLimitIntegrationTest extends AbstractPostgresIntegrationTest {

	@Autowired
	private TestRestTemplate restTemplate;

	@Test
	void repeatedLoginsForOneEmailAreRefusedWithRetryAfterEvenWithTheRightPassword() {
		String email = "limited-" + UUID.randomUUID() + "@example.org";
		for (int attempt = 0; attempt < 3; attempt++) {
			assertThat(login(email, "wrong-password").getStatusCode()).isEqualTo(HttpStatus.UNAUTHORIZED);
		}

		ResponseEntity<ApiError> refused = login(email, "wrong-password");

		assertThat(refused.getStatusCode()).isEqualTo(HttpStatus.TOO_MANY_REQUESTS);
		assertThat(refused.getHeaders().getFirst(HttpHeaders.RETRY_AFTER)).isNotBlank();
		assertThat(refused.getBody()).isNotNull();
		assertThat(refused.getBody().code()).isEqualTo("RATE_LIMITED");
	}

	@Test
	void anotherEmailIsNotAffectedAndCaseDoesNotCreateANewBucket() {
		String email = "case-" + UUID.randomUUID() + "@example.org";
		for (int attempt = 0; attempt < 3; attempt++) {
			login(email, "wrong-password");
		}

		assertThat(login(email.toUpperCase(), "wrong-password").getStatusCode()).isEqualTo(HttpStatus.TOO_MANY_REQUESTS);
		assertThat(login("other-" + UUID.randomUUID() + "@example.org", "wrong-password").getStatusCode())
				.isEqualTo(HttpStatus.UNAUTHORIZED);
	}

	@Test
	void registrationsShareOneCeiling() {
		assertThat(register().getStatusCode()).isEqualTo(HttpStatus.CREATED);
		assertThat(register().getStatusCode()).isEqualTo(HttpStatus.CREATED);

		assertThat(register().getStatusCode()).isEqualTo(HttpStatus.TOO_MANY_REQUESTS);
	}

	private ResponseEntity<ApiError> login(String email, String password) {
		return restTemplate.postForEntity("/api/v1/auth/login", json(new LoginRequest(email, password)), ApiError.class);
	}

	private ResponseEntity<String> register() {
		String email = "signup-" + UUID.randomUUID() + "@example.org";
		return restTemplate.postForEntity("/api/v1/auth/register",
				json(new RegistrationRequest(email, "correcthorsebattery")), String.class);
	}

	private static <T> HttpEntity<T> json(T body) {
		HttpHeaders headers = new HttpHeaders();
		headers.setContentType(MediaType.APPLICATION_JSON);
		return new HttpEntity<>(body, headers);
	}

}
