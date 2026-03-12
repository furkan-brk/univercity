FROM golang:1.22-alpine AS builder
WORKDIR /app
COPY pkg/ ./pkg/
COPY services/event/ ./services/event/
WORKDIR /app/services/event
RUN go mod download
RUN CGO_ENABLED=0 GOOS=linux go build -o /event-service ./cmd/main.go

FROM alpine:3.20
RUN apk --no-cache add ca-certificates tzdata
COPY --from=builder /event-service /event-service
EXPOSE 8006
CMD ["/event-service"]
