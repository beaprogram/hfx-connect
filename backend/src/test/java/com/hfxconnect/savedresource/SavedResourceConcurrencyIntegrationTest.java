package com.hfxconnect.savedresource;

import static org.assertj.core.api.Assertions.assertThat;

import com.hfxconnect.AbstractPostgresIntegrationTest;
import com.hfxconnect.category.Category;
import com.hfxconnect.category.CategoryRepository;
import com.hfxconnect.resource.CommunityResource;
import com.hfxconnect.resource.CostType;
import com.hfxconnect.resource.ResourceRepository;
import com.hfxconnect.user.Role;
import com.hfxconnect.user.TestUserFactory;
import com.hfxconnect.user.User;
import com.hfxconnect.user.UserRepository;
import java.time.Duration;
import java.time.Instant;
import java.util.List;
import java.util.UUID;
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
 * Two requests saving the same resource for the same user at once, such as a double tap. Deliberately not
 * {@code @Transactional}: the second save has to run in its own transaction and commit it, because an
 * insert conflict only surfaces as an error at that commit.
 */
class SavedResourceConcurrencyIntegrationTest extends AbstractPostgresIntegrationTest {

	@Autowired
	private SavedResourceService savedResourceService;

	@Autowired
	private SavedResourceRepository savedResourceRepository;

	@Autowired
	private ResourceRepository resourceRepository;

	@Autowired
	private CategoryRepository categoryRepository;

	@Autowired
	private UserRepository userRepository;

	@Autowired
	private PlatformTransactionManager transactionManager;

	@Autowired
	private JdbcTemplate jdbc;

	@Test
	void aSaveThatLosesTheRaceStillSucceeds() throws Exception {
		User user = userRepository.saveAndFlush(TestUserFactory.withRole(Role.USER));
		CommunityResource resource = activeResource();

		try (ExecutorService executor = Executors.newSingleThreadExecutor()) {
			// The first save holds its uncommitted row until the second is waiting on the unique index, so the
			// second has already seen "not saved yet" and is committed to inserting.
			Future<?> second = new TransactionTemplate(transactionManager).execute(status -> {
				savedResourceService.save(user.getId(), resource.getId());
				Future<?> racing = executor.submit(() -> savedResourceService.save(user.getId(), resource.getId()));
				awaitAnInsertBlockedOnALock();
				return racing;
			});

			second.get(10, TimeUnit.SECONDS);
		}

		assertThat(savedResourceRepository.findSavedResourceIds(user.getId(), List.of(resource.getId())))
				.containsExactly(resource.getId());
	}

	private void awaitAnInsertBlockedOnALock() {
		Instant deadline = Instant.now().plus(Duration.ofSeconds(10));
		while (Instant.now().isBefore(deadline)) {
			// PostgreSQL makes the second insert wait for the first transaction to finish.
			Integer blocked = jdbc.queryForObject(
					"SELECT count(*) FROM pg_locks WHERE locktype = 'transactionid' AND NOT granted", Integer.class);
			if (blocked != null && blocked > 0) {
				return;
			}
			try {
				Thread.sleep(20);
			} catch (InterruptedException e) {
				Thread.currentThread().interrupt();
				throw new IllegalStateException(e);
			}
		}
		throw new AssertionError("The second save never reached the unique index");
	}

	private CommunityResource activeResource() {
		String marker = UUID.randomUUID().toString();
		Category category = categoryRepository.saveAndFlush(
				new Category("Save race " + marker, "save race " + marker, "save-race-cat-" + marker, null));
		return resourceRepository.saveAndFlush(new CommunityResource(category, "Save race " + marker,
				"save-race-" + marker, "A helpful community resource.", "123 Main St", null, "Halifax", "NS", "B3H 4R2",
				null, null, null, CostType.UNKNOWN, null, null));
	}

}
