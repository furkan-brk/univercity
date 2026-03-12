FROM golang:1.22-alpine AS builder
WORKDIR /app
COPY pkg/ ./pkg/
COPY services/chat/ ./services/chat/
WORKDIR /app/services/chat
RUN go mod download
RUN CGO_ENABLED=0 GOOS=linux go build -o /chat-service ./cmd/main.go

FROM alpine:3.20
RUN apk --no-cache add ca-certificates tzdata
COPY --from=builder /chat-service /chat-service
EXPOSE 8004
CMD ["/chat-service"]
