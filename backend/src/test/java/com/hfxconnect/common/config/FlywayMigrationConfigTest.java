package com.hfxconnect.common.config;

import static org.assertj.core.api.Assertions.assertThat;

import org.junit.jupiter.api.Test;

class FlywayMigrationConfigTest {

	@Test
	void sampleDataIsLoadedOnlyWhenTheDemoFlagIsOn() {
		assertThat(FlywayMigrationConfig.locations(false)).containsExactly("classpath:db/migration");
		assertThat(FlywayMigrationConfig.locations(true)).containsExactly("classpath:db/migration", "classpath:db/demo");
	}

}
