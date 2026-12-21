# Container image for the backend, used by the public demo on Render (see render.yaml and
# docs/deployment.md). Two stages: build with the Maven wrapper, run on a JRE only.

FROM eclipse-temurin:21-jdk AS build
WORKDIR /app
COPY .mvn/ .mvn/
COPY mvnw pom.xml ./
RUN chmod +x mvnw && ./mvnw --batch-mode --quiet dependency:go-offline
COPY src/ src/
# Tests run in CI against a real PostGIS container; the image build only packages.
RUN ./mvnw --batch-mode --quiet -DskipTests package \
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
