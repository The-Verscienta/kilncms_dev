# kilncms.dev's image: kiln_cms's release image plus ffmpeg and ffprobe.
#
# kiln_cms leaves ffmpeg out because it is optional there. With it, Kiln reads
# the duration of audio and video, makes video posters and strips the metadata
# (GPS position, device) of an upload.
#
# CORE_IMAGE is the image the workflow has just built from kiln_cms's own
# Dockerfile, by digest. CMD, HEALTHCHECK, labels and environment are inherited.
ARG CORE_IMAGE
FROM ${CORE_IMAGE}

USER root
RUN apt-get update -y \
  && apt-get install -y --no-install-recommends ffmpeg \
  && apt-get clean && rm -f /var/lib/apt/lists/*_*
USER nobody
