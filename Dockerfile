FROM --platform=$BUILDPLATFORM golang:1.27-alpine AS builder
WORKDIR /src
COPY go.mod go.sum ./
RUN go mod download
COPY . .

ARG TARGETOS
ARG TARGETARCH
ARG VERSION=v1.28.2

RUN CGO_ENABLED=0 GOOS=${TARGETOS} GOARCH=${TARGETARCH} \
    go build -trimpath \
    -ldflags="-s -w -extldflags '-static'" \
    -o /out/anubis ./cmd/anubis

FROM alpine:3.24
WORKDIR /
COPY --from=builder /out/anubis /ko-app/anubis
USER 1000:1000
ENTRYPOINT ["/ko-app/anubis"]
