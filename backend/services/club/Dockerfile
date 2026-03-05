FROM golang:1.22-alpine AS builder
WORKDIR /app
COPY pkg/ ./pkg/
COPY services/club/ ./services/club/
WORKDIR /app/services/club
RUN go mod download
RUN CGO_ENABLED=0 GOOS=linux go build -o /club-service ./cmd/main.go

FROM alpine:3.20
RUN apk --no-cache add ca-certificates tzdata
COPY --from=builder /club-service /club-service
EXPOSE 8005
CMD ["/club-service"]
