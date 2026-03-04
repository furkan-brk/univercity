FROM golang:1.22-alpine AS builder
WORKDIR /app
COPY gateway/ ./gateway/
WORKDIR /app/gateway
RUN go mod download
RUN CGO_ENABLED=0 GOOS=linux go build -o /gateway ./cmd/main.go

FROM alpine:3.20
RUN apk --no-cache add ca-certificates
COPY --from=builder /gateway /gateway
EXPOSE 8000
CMD ["/gateway"]
