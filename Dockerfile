FROM registry.access.redhat.com/hi/go:1.26.11-fips-builder-1794621086@sha256:51eb26ad494c633f91c7a6281a1b8c789f4a254a8832cf6411e13139622fbe13 AS builder
USER 1001
ENV GOCACHE=/tmp/go-build GOMODCACHE=/tmp/go-mod
WORKDIR /workspace
COPY go.mod go.sum ./
RUN go mod download
COPY cmd cmd
COPY internal internal
RUN CGO_ENABLED=1 go build -ldflags "-w -s" -o /tmp/frontend-asset-proxy cmd/proxy/main.go

FROM registry.access.redhat.com/hi/go:1.26.11-fips-1794621086@sha256:97cb0a58fb5feaa3cf715204eadb869d237c07bb4024f8e199f75a97d9c68aee
WORKDIR /
COPY --from=builder /tmp/frontend-asset-proxy /usr/bin/frontend-asset-proxy
USER 1001
EXPOSE 8080
CMD ["/usr/bin/frontend-asset-proxy"]
