FROM registry.access.redhat.com/ubi9/go-toolset:1.27.5-1797545153@sha256:52315e9945ed5fb419d5f6325303373c4141277634a2791082fe4af52b437293 as builder
USER 0
WORKDIR /workspace
COPY . .
RUN make build

FROM builder AS test
RUN make test

FROM registry.access.redhat.com/ubi9-minimal:9.9-1797496055@sha256:47b58c9be571650bbf7007cd1a8249889cf72c0bfc2b01e62256284911d9d986 AS prod
LABEL konflux.additional-tags=1.0.0
COPY --from=builder /workspace/alert-translator  /bin/alert-translator
RUN microdnf update -y && microdnf install -y git && microdnf install -y ca-certificates
ENTRYPOINT  [ "/bin/alert-translator" ]
