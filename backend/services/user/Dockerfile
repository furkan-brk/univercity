FROM golang:1.22-alpine AS builder
WORKDIR /app
COPY pkg/ ./pkg/
COPY services/user/ ./services/user/
WORKDIR /app/services/user
RUN go mod download
RUN CGO_ENABLED=0 GOOS=linux go build -o /user-service ./cmd/main.go

FROM alpine:3.20
RUN apk --no-cache add ca-certificates tzdata
COPY --from=builder /user-service /user-service
EXPOSE 8002
CMD ["/user-service"]
