# Generated code. Do not edit. Generator: SwiftVaporGenerator.
FROM swift:6.4 AS build

WORKDIR /build
COPY Package.swift ./
RUN swift package resolve
COPY Sources ./Sources
RUN swift build -c release

FROM swift:6.4

WORKDIR /app
COPY --from=build /build/.build/release/Run ./Run

EXPOSE 8080
ENTRYPOINT ["./Run"]
CMD ["serve", "--hostname", "0.0.0.0"]
