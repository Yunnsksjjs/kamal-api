FROM golang:1.22-bookworm AS build
WORKDIR /src

COPY go.mod ./
# optional sum if present
COPY go.sum* ./

# tidy creates go.sum and resolves deps
RUN go mod tidy

COPY . .
RUN CGO_ENABLED=0 GOOS=linux go build -o /out/shopify_checker .

FROM debian:bookworm-slim
RUN apt-get update && apt-get install -y --no-install-recommends ca-certificates \
 && rm -rf /var/lib/apt/lists/*
WORKDIR /app
COPY --from=build /out/shopify_checker /app/shopify_checker
COPY sites.txt /app/sites.txt
ENV PORT=8081
EXPOSE 8081
CMD ["/app/shopify_checker"]
