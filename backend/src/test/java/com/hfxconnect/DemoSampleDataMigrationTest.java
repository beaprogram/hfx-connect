package com.hfxconnect;

import static org.assertj.core.api.Assertions.assertThat;

import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Statement;
import org.flywaydb.core.Flyway;
import org.junit.jupiter.api.BeforeAll;
import org.junit.jupiter.api.Test;

/**
 * The public demo's sample data, applied with the real migrations to a database of its own inside the shared
 * container, so the listings never reach the database the other integration tests use.
 */
class DemoSampleDataMigrationTest {

	private static final String DATABASE = "demo_sample_data_check";
	private static final int SAMPLE_RESOURCES = 32;

	private static String url;

	@BeforeAll
	static void createSeparateDatabase() throws SQLException {
		try (Connection admin = connect(AbstractPostgresIntegrationTest.POSTGRES.getJdbcUrl());
				Statement statement = admin.createStatement()) {
			statement.execute("DROP DATABASE IF EXISTS " + DATABASE);
			statement.execute("CREATE DATABASE " + DATABASE);
		}
		String base = AbstractPostgresIntegrationTest.POSTGRES.getJdbcUrl();
		int slash = base.lastIndexOf('/');
		int query = base.indexOf('?', slash);
		url = base.substring(0, slash + 1) + DATABASE + (query == -1 ? "" : base.substring(query));
	}

	@Test
	void appliesCleanlyAndRunningAgainChangesNothing() throws SQLException {
		migrate();
		long resources = count("SELECT count(*) FROM resources");
		long hours = count("SELECT count(*) FROM resource_operating_hours");

		migrate();
		try (Connection connection = connect(url); Statement statement = connection.createStatement()) {
			statement.execute("UPDATE flyway_schema_history SET checksum = 0 WHERE script = 'R__demo_sample_data.sql'");
		}
		migrate();

		assertThat(resources).isEqualTo(SAMPLE_RESOURCES);
		assertThat(hours).isEqualTo(SAMPLE_RESOURCES * 7L);
		assertThat(count("SELECT count(*) FROM resources")).isEqualTo(resources);
		assertThat(count("SELECT count(*) FROM resource_operating_hours")).isEqualTo(hours);
	}

	@Test
	void everyListingIsMarkedAsSampleAndUsesOnlyFictionalContactDetails() throws SQLException {
		migrate();

		assertThat(count("SELECT count(*) FROM resources WHERE description NOT LIKE 'Sample listing for the demo.%'"))
				.isZero();
		assertThat(count("SELECT count(*) FROM resources WHERE email NOT LIKE '%@example.org'")).isZero();
		assertThat(count("SELECT count(*) FROM resources WHERE phone !~ '^902-555-01[0-9]{2}$'")).isZero();
		assertThat(count("SELECT count(*) FROM resources WHERE location IS NULL")).isZero();
		assertThat(count("SELECT count(*) FROM users")).isZero();
	}

	@Test
	void listingsSitInsideTheHalifaxRegion() throws SQLException {
		migrate();

		assertThat(count("""
				SELECT count(*) FROM resources
				WHERE NOT ST_DWithin(location, ST_SetSRID(ST_MakePoint(-63.5752, 44.6488), 4326)::geography, 25000)
				""")).isZero();
	}

	private static void migrate() {
		Flyway.configure()
				.dataSource(url, AbstractPostgresIntegrationTest.POSTGRES.getUsername(),
						AbstractPostgresIntegrationTest.POSTGRES.getPassword())
				.locations("classpath:db/migration", "classpath:db/demo")
				.load()
				.migrate();
	}

	private static long count(String sql) throws SQLException {
		try (Connection connection = connect(url);
				Statement statement = connection.createStatement();
				ResultSet result = statement.executeQuery(sql)) {
			result.next();
			return result.getLong(1);
		}
	}

	private static Connection connect(String jdbcUrl) throws SQLException {
		return DriverManager.getConnection(jdbcUrl, AbstractPostgresIntegrationTest.POSTGRES.getUsername(),
				AbstractPostgresIntegrationTest.POSTGRES.getPassword());
	}

}
