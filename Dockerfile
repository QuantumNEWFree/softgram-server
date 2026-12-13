FROM golang:1.25-alpine AS builder
WORKDIR /app
COPY go.mod go.sum ./
RUN go mod download
COPY . .
# Собираем утилиту управления
RUN go build -o owpengram-ctl ./cmd/owpengram-ctl
# Собираем сам сервер
RUN go build -o owpengram-server ./cmd/telesrv
# Собираем админ-панель (если папка называется иначе, проверь путь)
RUN go build -o owpengram-admin-panel ./cmd/telesrv-admin

FROM alpine:latest
WORKDIR /app
# Копируем все собранные бинарники
COPY --from=builder /app/owpengram-ctl .
COPY --from=builder /app/owpengram-server .
COPY --from=builder /app/owpengram-admin-panel .

# Копируем .env.example и создаем .env
COPY .env.example .
COPY .env.example .env

EXPOSE 2398 2600
ENTRYPOINT ["./owpengram-ctl"]
