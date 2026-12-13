# ЭТАП 1: Сборка
FROM golang:1.25-alpine AS builder
WORKDIR /app
COPY go.mod go.sum ./
RUN go mod download
COPY . .

# Собираем все три программы
RUN go build -o owpengram-ctl ./cmd/owpengram-ctl
RUN go build -o owpengram-server ./cmd/telesrv
RUN go build -o owpengram-admin-panel ./cmd/telesrv-admin

# ЭТАП 2: Финальный образ (легкий, без компилятора)
FROM alpine:latest
WORKDIR /app
RUN apk add --no-cache ca-certificates tzdata

# Копируем бинарники в корень
COPY --from=builder /app/owpengram-ctl .
COPY --from=builder /app/owpengram-server .
COPY --from=builder /app/owpengram-admin-panel .

# Создаем папку bin и копируем туда же (на всякий случай, чтобы ctl точно нашла)
RUN mkdir -p /app/bin
RUN cp /app/owpengram-ctl /app/bin/
RUN cp /app/owpengram-server /app/bin/
RUN cp /app/owpengram-admin-panel /app/bin/

COPY .env.example .
COPY .env.example .env

EXPOSE 2398 2600
ENTRYPOINT ["/app/owpengram-ctl"]
