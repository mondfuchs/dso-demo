FROM maven:3.9-eclipse-temurin-17 AS build
WORKDIR /app
COPY . .
RUN mvn package -DskipTests


FROM eclipse-temurin:17-jre-alpine AS run
RUN apk upgrade --no-cache
COPY --from=build /app/target/demo-0.0.1-SNAPSHOT.jar /run/demo.jar
ARG USER=devops
ENV HOME=/home/$USER
RUN adduser --disabled-password $USER && \
    chown $USER:$USER /run/demo.jar

HEALTHCHECK --interval=30s --timeout=10s --retries=2 --start-period=20s \
    CMD wget -q -O /dev/null http://localhost:8080/ || exit 1

USER $USER
EXPOSE 8080
CMD java -jar /run/demo.jar