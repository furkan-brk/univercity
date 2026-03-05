FROM golang:1.22-alpine AS builder
WORKDIR /app
COPY pkg/ ./pkg/
COPY services/content/ ./services/content/
WORKDIR /app/services/content
RUN go mod download
RUN CGO_ENABLED=0 GOOS=linux go build -o /content-service ./cmd/main.go

FROM alpine:3.20
RUN apk --no-cache add ca-certificates tzdata
COPY --from=builder /content-service /content-service
EXPOSE 8003
CMD ["/content-service"]
