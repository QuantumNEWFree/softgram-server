FROM golang:1.25-alpine
WORKDIR /app
COPY . .
# Собираем управляющую утилиту
RUN go build -o owpengram-ctl ./cmd/owpengram-ctl
# Создаем .env
RUN cp .env.example .env

EXPOSE 2398 2600
ENTRYPOINT ["./owpengram-ctl"]
