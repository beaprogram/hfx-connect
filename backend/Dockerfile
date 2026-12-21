# Container image for the backend, used by the public demo on Render (see render.yaml and
# docs/deployment.md). Two stages: build with Maven, run on a JRE only.

# The Maven image already contains Maven, so the build does not download it through the wrapper.
FROM maven:3.9-eclipse-temurin-21 AS build
WORKDIR /app
COPY pom.xml ./
# Maven Central occasionally refuses a request; retry the dependency download before giving up.
RUN for attempt in 1 2 3; do mvn --batch-mode --quiet dependency:go-offline && break; \
	if [ "$attempt" = 3 ]; then exit 1; fi; sleep 10; done
COPY src/ src/
# Tests run in CI against a real PostGIS container; the image build only packages.
RUN mvn --batch-mode --quiet -DskipTests package \
	&& cp target/backend-*.jar app.jar

FROM eclipse-temurin:21-jre
WORKDIR /app
RUN useradd --system --uid 10001 app
COPY --from=build /app/app.jar app.jar
USER app
EXPOSE 8080
# Small free-tier instances: size the heap from the container limit and use the serial collector.
ENV JAVA_TOOL_OPTIONS="-XX:MaxRAMPercentage=70 -XX:+UseSerialGC -XX:TieredStopAtLevel=1"
ENTRYPOINT ["java", "-jar", "app.jar"]
