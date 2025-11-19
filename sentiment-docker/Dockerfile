# Build stage
FROM maven:3.9.9-eclipse-temurin-21 AS build
WORKDIR /app

COPY pom.xml .
COPY src ./src

RUN mvn -B -DskipTests package

# Runtime stage
FROM amazoncorretto:21-alpine3.19
WORKDIR /app

# Create non-root user for a slimmer, safer runtime
RUN addgroup -S spring && adduser -S spring -G spring

COPY --from=build /app/target/sentiment-docker-1.0.0.jar app.jar

EXPOSE 8080
USER spring

ENTRYPOINT ["java", "-jar", "/app/app.jar"]
