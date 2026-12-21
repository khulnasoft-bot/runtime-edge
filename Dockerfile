# syntax=docker/dockerfile:1.4

FROM rust:1.79.0-bookworm as builder

ARG TARGETPLATFORM
ARG GIT_V_VERSION
ARG ONNXRUNTIME_VERSION=1.17.0
ARG PROFILE=release
ARG FEATURES

RUN apt-get update && apt-get install -y llvm-dev libclang-dev clang cmake binutils

WORKDIR /usr/src/runtime-edge

COPY . .

RUN --mount=type=cache,target=/usr/local/cargo/registry,id=${TARGETPLATFORM} --mount=type=cache,target=/usr/src/runtime-edge/target,id=${TARGETPLATFORM} \
    GIT_V_TAG=${GIT_V_VERSION} cargo build --profile ${PROFILE} --features "${FEATURES}" && \
    mv /usr/src/runtime-edge/target/${PROFILE}/runtime-edge /root

RUN objcopy --compress-debug-sections \
    --only-keep-debug \
    /root/runtime-edge \
    /root/runtime-edge.debug
RUN objcopy --strip-debug \
    --add-gnu-debuglink=/root/runtime-edge.debug \
    /root/runtime-edge

RUN ./scripts/install_onnx.sh $ONNXRUNTIME_VERSION $TARGETPLATFORM /root/libonnxruntime.so
RUN ./scripts/download_models.sh

FROM debian:bookworm-slim

RUN apt-get update && apt-get install -y libssl-dev && rm -rf /var/lib/apt/lists/*
RUN apt-get remove -y perl && apt-get autoremove -y

COPY --from=builder /root/runtime-edge /usr/local/bin/runtime-edge
COPY --from=builder /root/runtime-edge.debug /usr/local/bin/runtime-edge.debug
COPY --from=builder /root/libonnxruntime.so /usr/local/bin/libonnxruntime.so
COPY --from=builder /usr/src/runtime-edge/models /etc/ai/models

ENV ORT_DYLIB_PATH=/usr/local/bin/libonnxruntime.so
ENV SB_AI_MODELS_DIR=/etc/ai/models

ENTRYPOINT ["runtime-edge"]
