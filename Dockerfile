# syntax=docker/dockerfile:1

FROM --platform=$BUILDPLATFORM ghcr.io/openasy/base-build:0.1.0 AS build
ARG TARGETARCH
COPY . .
# Pyroscope for the platform being built, checked against the checksum pinned in the script (ADR 0027, 0068).
RUN --mount=type=cache,target=/root/.npm node scripts/pyroscope.ts linux "$TARGETARCH" /app/vendor \
  && openasy-build vendor/pyroscope

# Node runs the TypeScript sources directly; only production dependencies are copied. Pyroscope is one static binary,
# so the image needs nothing else (ADR 0068).
FROM ghcr.io/openasy/base:0.1.0
COPY --from=build /out /
# SQLite and Pyroscope's storage live in /data, so the root filesystem can be read-only (ADR 0022).
ENV PROFILING_DATA=/data
VOLUME /data
EXPOSE 8080
