FROM golang:1.25-alpine AS builder
WORKDIR /app
COPY go.mod go.sum ./
RUN go mod download
COPY . .
# Собираем утилиту управления
RUN go build -o owpengram-ctl ./cmd/owpengram-ctl
# На всякий случай собираем сам сервер
RUN go build -o telesrv ./cmd/telesrv

FROM alpine:latest
WORKDIR /app
# Копируем собранные бинарники
COPY --from=builder /app/owpengram-ctl .
COPY --from=builder /app/telesrv .

# Копируем .env.example И как .env.example, И как .env
COPY .env.example .
COPY .env.example .env

EXPOSE 2398 2600
ENTRYPOINT ["./owpengram-ctl"]
