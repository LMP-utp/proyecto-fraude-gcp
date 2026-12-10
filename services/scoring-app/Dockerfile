# Etapa 1: Build
FROM golang:1.22-alpine AS builder
WORKDIR /app
COPY go.mod ./
COPY . .
RUN CGO_ENABLED=0 GOOS=linux go build -o /scoring-app .

# Etapa 2: Runtime Final (imagen mínima sin root)
FROM gcr.io/distroless/static-debian12
COPY --from=builder /scoring-app /scoring-app
USER nonroot:nonroot
EXPOSE 8080
ENTRYPOINT ["/scoring-app"]