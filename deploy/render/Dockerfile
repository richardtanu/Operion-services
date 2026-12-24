# SIT server on Render's free plan: render.yaml at the repo root builds this
# file, with the repo root as the build context.
#
# It lives here, not at the repo root, on purpose: Railway (the main host,
# down since 30 Oct 2026) builds this repo by auto-detecting a Maven project,
# and a Dockerfile at the root would change how Railway builds it.

FROM maven:3.9.9-eclipse-temurin-21 AS build
WORKDIR /src
COPY pom.xml .
RUN mvn -B -q dependency:go-offline
COPY src ./src
RUN mvn -B -q package -DskipTests

FROM eclipse-temurin:21-jre
WORKDIR /app
COPY --from=build /src/target/operion-0.0.1-SNAPSHOT.jar app.jar

# Render's free instance has 512 MB and a tenth of a CPU. Serial GC and the
# C1 compiler only start faster and use less memory; the heap leaves room for
# the rest of the JVM.
ENV JAVA_TOOL_OPTIONS="-XX:MaxRAMPercentage=65 -XX:+UseSerialGC -XX:TieredStopAtLevel=1 -Xss512k"

# Render tells the app which port to listen on in PORT.
EXPOSE 8080
CMD ["sh", "-c", "exec java -Dserver.port=${PORT:-8080} -jar app.jar"]
