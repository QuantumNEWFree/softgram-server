FROM golang:1.25-alpine AS builder
WORKDIR /app
COPY go.mod go.sum ./
RUN go mod download
COPY . .
# Собираем утилиту управления
RUN go build -o owpengram-ctl ./cmd/owpengram-ctl
# Собираем сам сервер и кладем его в bin/owpengram-server
RUN go build -o bin/owpengram-server ./cmd/telesrv

FROM alpine:latest
WORKDIR /app
# Копируем бинарники
COPY --from=builder /app/owpengram-ctl .
COPY --from=builder /app/bin/owpengram-server ./bin/

# Копируем .env.example и создаем .env
COPY .env.example .
COPY .env.example .env

EXPOSE 2398 2600
# Запускаем через owpengram-ctl
ENTRYPOINT ["./owpengram-ctl"]
