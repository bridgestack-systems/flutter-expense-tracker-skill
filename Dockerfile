FROM dart:3.1-sdk AS build

WORKDIR /app
COPY pubspec.yaml pubspec.lock ./
RUN dart pub get

COPY . .
RUN dart pub get --offline
RUN dart compile exe lib/main.dart -o server

FROM alpine:3.18
RUN apk --no-cache add ca-certificates
WORKDIR /app
COPY --from=build /app/server ./

EXPOSE 8080

CMD ["./server"]