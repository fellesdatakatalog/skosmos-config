FROM maven:3.10-eclipse-temurin-25-alpine AS builder

WORKDIR /app

COPY ./apps/skosmos-store/pom.xml ./pom.xml
COPY ./apps/skosmos-store/src ./src

RUN mvn clean install

FROM eclipse-temurin:25-jre-alpine

ARG USER=default
ENV HOME=/home/$USER
WORKDIR $HOME

ENV TZ=Europe/Oslo
RUN ln -snf /usr/share/zoneinfo/$TZ /etc/localtime && echo $TZ > /etc/timezone

# install sudo as root
RUN apk add --update sudo

RUN adduser -D $USER \
        && echo "$USER ALL=(ALL) NOPASSWD: ALL" > /etc/sudoers.d/$USER \
        && chmod 0440 /etc/sudoers.d/$USER

USER $USER

RUN mkdir $HOME/config && chmod 777 $HOME/config
RUN mkdir $HOME/store && chmod 777 $HOME/store

COPY --from=builder --chown=$USER app/target/app.jar app.jar
CMD ["java", "-XX:+UseZGC", "-Xmx2g", "-jar", "app.jar"]
