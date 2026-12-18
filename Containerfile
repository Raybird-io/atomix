# Defaults = the main image, atomix (Bazzite + Umbriel).
# `just build atomix-cosmic` swaps them for the COSMIC side option. Must stay above FROM.
ARG BASE_IMAGE=ghcr.io/ublue-os/bazzite-gnome
ARG FEDORA_VERSION=stable

FROM scratch AS ctx
COPY build_files /build_files
COPY system_files /system_files
COPY umbriel /umbriel

FROM ${BASE_IMAGE}:${FEDORA_VERSION}
ARG IMAGE=atomix

RUN --mount=type=bind,from=ctx,source=/,target=/ctx \
    --mount=type=cache,dst=/var/cache \
    --mount=type=cache,dst=/var/log \
    --mount=type=tmpfs,dst=/tmp \
    bash /ctx/build_files/build.sh "${IMAGE}"

RUN bootc container lint
