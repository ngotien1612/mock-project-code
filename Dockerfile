# ==============================================================================
# CodeForge Full-Stack Production Container (Render Free Tier Optimized)
# ==============================================================================
# Stage 1: Build Spring Boot JAR with Maven + Java 21
FROM maven:3.9.9-eclipse-temurin-21 AS build
WORKDIR /build

# Cache Maven dependencies first
COPY backend/pom.xml ./pom.xml
RUN mvn -B -q dependency:go-offline

# Copy source and build fat JAR
COPY backend/src ./src
RUN mvn -B -q clean package -DskipTests

# Stage 2: Lightweight Java 21 JRE Runtime serving Backend API + Frontend Static Files
FROM eclipse-temurin:21-jre-alpine
WORKDIR /app

COPY --from=build /build/target/*.jar /app/app.jar
COPY frontend /app/frontend

EXPOSE 8080
ENV SPRING_PROFILES_ACTIVE=prod

# Tune JVM memory for 512MB container (Render Free Tier)
ENTRYPOINT ["sh", "-c", "java -XX:+UseSerialGC -Xms128m -Xmx384m -Djava.security.egd=file:/dev/./urandom -jar /app/app.jar"]
