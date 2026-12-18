# Atomix: one repo, two images. `just build` passes these in:
#   VARIANT         cosmic (image "atomix") or umbriel (image "atomix-umbriel")
#   BASE_IMAGE      from build_files/variants/<variant>.base
#   FEDORA_VERSION  newest stable Fedora, from build_files/fedora-version.sh
# The defaults below are only used if you build without `just build`.
# These must stay above the first FROM.
ARG FEDORA_VERSION=45
ARG BASE_IMAGE=quay.io/fedora-ostree-desktops/cosmic-atomic

# Build files (not part of the final OS)
FROM scratch AS ctx
COPY build_files /build_files
COPY system_files /system_files

# Base OS
FROM ${BASE_IMAGE}:${FEDORA_VERSION}
ARG VARIANT=cosmic

RUN --mount=type=bind,from=ctx,source=/,target=/ctx \
    --mount=type=cache,dst=/var/cache \
    --mount=type=cache,dst=/var/log \
    --mount=type=tmpfs,dst=/tmp \
    bash /ctx/build_files/build.sh "${VARIANT}"

RUN bootc container lint
