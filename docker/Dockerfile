# syntax=docker/dockerfile:1
# GT-MEM: the published Linux release, samtools, and the script that downloads ready-made hg38 files.
# Build from the repository's top folder, on a 64-bit Intel or AMD computer with AVX2:
#   docker build -f docker/Dockerfile -t gt-mem:2.1.1 .
FROM debian:13-slim@sha256:faa19aad47c2bab02ff384beff2e98af8a452d6a089015a639b502e123d48979 AS unpack
ARG VERSION=2.1.1
ARG SHA256=d64a36db63fabde34756298616cc1375339dc1631d8cc0043600819ffd706cd1
ADD --checksum=sha256:${SHA256} https://github.com/gthamada/gt-mem/releases/download/v${VERSION}/gt-mem-${VERSION}-linux-x86_64.tar.gz /tmp/gt-mem.tar.gz
# The release is readable by its owner only; the image must also work for other users (docker run -u).
RUN tar -xzf /tmp/gt-mem.tar.gz -C /tmp \
 && mv /tmp/gt-mem-${VERSION}-linux-x86_64/payload /opt/gt-mem \
 && cd /opt/gt-mem && sha256sum -c --quiet SHA256SUMS && chmod -R a+rX,go-w . && chown -R root:root .

FROM debian:13-slim@sha256:faa19aad47c2bab02ff384beff2e98af8a452d6a089015a639b502e123d48979
ARG VERSION=2.1.1
LABEL org.opencontainers.image.title="GT-MEM" \
 org.opencontainers.image.description="GeneTreat MEM: a faster short-read aligner based on bwa-mem3, with samtools" \
 org.opencontainers.image.version="${VERSION}" \
 org.opencontainers.image.authors="I. Hamada, Gene Treat" \
 org.opencontainers.image.url="https://github.com/gthamada/gt-mem" \
 org.opencontainers.image.source="https://github.com/gthamada/gt-mem" \
 org.opencontainers.image.licenses="MIT"
# samtools: sorted BAM. curl and zstd: get-hg38.sh. procps: Nextflow's task reports need "ps".
RUN apt-get update && apt-get install -y --no-install-recommends ca-certificates curl procps samtools zlib1g zstd \
 && rm -rf /var/lib/apt/lists/* /var/cache/apt/* /var/log/apt /var/log/dpkg.log /var/cache/ldconfig/aux-cache
COPY --from=unpack /opt/gt-mem /opt/gt-mem
COPY --chmod=755 scripts/get-hg38.sh /usr/local/bin/get-hg38.sh
RUN ln -s /opt/gt-mem/bin/gt-mem /usr/local/bin/gt-mem && /opt/gt-mem/bin/self-test
# With "docker run --init", Ctrl-C then stops every program of a pipe and not only the shell.
ENV LC_ALL=C.UTF-8 TINI_KILL_PROCESS_GROUP=1
WORKDIR /data
# No ENTRYPOINT: workflow tools start their own shell in the image.
CMD ["gt-mem", "--help"]
