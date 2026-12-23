FROM registry.access.redhat.com/ubi9/go-toolset:1.27.5-1797913595@sha256:e4d929b06a0eb3388e3cd3ffa031f405e3c42426e1b04d3641dae07b89abd195 as builder
USER 0
WORKDIR /workspace
COPY . .
RUN make build

FROM builder AS test
RUN make test

FROM registry.access.redhat.com/ubi9-minimal:9.9-1797957508@sha256:ef035740c07083958046691de352cf88de710866187d28116e9616afb55e8215 AS prod
LABEL konflux.additional-tags=1.0.0
COPY --from=builder /workspace/alert-translator  /bin/alert-translator
RUN microdnf update -y && microdnf install -y git && microdnf install -y ca-certificates
ENTRYPOINT  [ "/bin/alert-translator" ]
