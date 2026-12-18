# Atomix. `just build` passes in:
#   VARIANT     which image to build (umbridux)
#   BASE_IMAGE  from the BASE_IMAGE line in build_files/<variant>.sh
ARG BASE_IMAGE=ghcr.io/ublue-os/bazzite-gnome:stable

# Build files (not part of the final OS)
FROM scratch AS ctx
COPY build_files /build_files
COPY system_files /system_files

# Base OS
FROM ${BASE_IMAGE}
ARG VARIANT=umbridux

RUN --mount=type=bind,from=ctx,source=/,target=/ctx \
    --mount=type=cache,dst=/var/cache \
    --mount=type=cache,dst=/var/log \
    --mount=type=tmpfs,dst=/tmp \
    bash /ctx/build_files/build.sh "${VARIANT}"

RUN bootc container lint
