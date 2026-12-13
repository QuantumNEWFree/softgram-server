# ЭТАП 1: Сборка (здесь много памяти, чтобы собрать бинарники)
FROM golang:1.25-alpine AS builder
WORKDIR /app
COPY go.mod go.sum ./
RUN go mod download
COPY . .

# Собираем все три программы и даем им нужные имена
RUN go build -o owpengram-ctl ./cmd/owpengram-ctl
RUN go build -o owpengram-server ./cmd/telesrv
RUN go build -o owpengram-admin-panel ./cmd/telesrv-admin

# ЭТАП 2: Финальный образ (здесь мы просто запускаем готовое)
FROM alpine:latest
WORKDIR /app

# Нужные пакеты для работы сети и SSL (чтобы подключиться к Nhost)
RUN apk add --no-cache ca-certificates tzdata

# Копируем готовые бинарники с первого этапа
COPY --from=builder /app/owpengram-ctl .
COPY --from=builder /app/owpengram-server .
COPY --from=builder /app/owpengram-admin-panel .

# Копируем конфиг
COPY .env.example .
COPY .env.example .env

EXPOSE 2398 2600
ENTRYPOINT ["./owpengram-ctl"]
