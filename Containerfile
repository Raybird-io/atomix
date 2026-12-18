# Set by `just build` (defaults are for building without it). Must stay above FROM.
ARG BASE_IMAGE=quay.io/fedora-ostree-desktops/cosmic-atomic
ARG FEDORA_VERSION=45

FROM scratch AS ctx
COPY build_files /build_files
COPY system_files /system_files
COPY umbriel /umbriel

FROM ${BASE_IMAGE}:${FEDORA_VERSION}
ARG VARIANT=cosmic

RUN --mount=type=bind,from=ctx,source=/,target=/ctx \
    --mount=type=cache,dst=/var/cache \
    --mount=type=cache,dst=/var/log \
    --mount=type=tmpfs,dst=/tmp \
    bash /ctx/build_files/build.sh "${VARIANT}"

RUN bootc container lint
