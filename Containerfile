FROM alpine:3.25 AS base
RUN apk add --no-cache ca-certificates iproute2 nftables
ARG TARGETARCH
COPY --chmod=755 ${TARGETARCH}/geph5 ${TARGETARCH}/geph5-client /usr/local/bin/
FROM base AS geph5-client
ENTRYPOINT ["/usr/local/bin/geph5-client"]
FROM base AS geph5-app
ENTRYPOINT ["/usr/local/bin/geph5"]
