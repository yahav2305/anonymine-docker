ARG ANONYMINE_VERSION=0.6.45

FROM alpine:3 AS build
ARG ANONYMINE_VERSION

WORKDIR /app

RUN apk add curl --no-cache
RUN curl https://oskog97.com/archive/anonymine/anonymine-${ANONYMINE_VERSION}.tar.xz --output anonymine-${ANONYMINE_VERSION}.tar.xz && \
    curl https://oskog97.com/archive/anonymine/sha256 --output sha256.txt && \
    sed -i "/anonymine-${ANONYMINE_VERSION}.tar.xz/!d" sha256.txt && \
    sha256sum -c sha256.txt && \
    tar -xJf anonymine-${ANONYMINE_VERSION}.tar.xz && \
    rm -rf anonymine-${ANONYMINE_VERSION}.tar.xz

FROM python:3.12-alpine
ARG ANONYMINE_VERSION

WORKDIR /app

RUN apk add make --no-cache

COPY --from=build /app/anonymine-${ANONYMINE_VERSION} /app/

RUN ./configure
RUN make install

ENTRYPOINT [ "anonymine" ]
