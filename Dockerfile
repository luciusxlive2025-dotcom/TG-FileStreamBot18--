FROM --platform=$BUILDPLATFORM golang:1.25-alpine3.21 AS builder
ARG TARGETOS
ARG TARGETARCH
WORKDIR /app
COPY . .
RUN CGO_ENABLED=0 GOOS=${TARGETOS} GOARCH=${TARGETARCH} go build -o /app/fsb -ldflags="-w -s" ./cmd/fsb

FROM alpine:3.21
RUN apk add --no-cache ca-certificates && mkdir -p /app/sessions && chmod -R 777 /app
WORKDIR /app
COPY --from=builder /app/fsb /app/fsb
RUN ln -s /app/fsb /usr/local/bin/fsb
EXPOSE 7860
ENTRYPOINT ["/app/fsb", "run"]
