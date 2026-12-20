# Stage 1: turn the LemMinX uber jar into a native binary (dynamically linked: the
# -muslib images that build fully static binaries are amd64 only)
FROM container-registry.oracle.com/graalvm/native-image:21 AS lemminx

# LemMinX release to package, pinned by the SHA-256 of its uber jar.
# Refreshed automatically by .github/workflows/build.yaml.
ARG LEMMINX_VERSION=0.27.0
ARG LEMMINX_SHA256=e2cc7cd4f15532b3fca13c9d8ff24f57ed3a3c78fb7e7f2a264556e284599286

WORKDIR /build
ADD https://download.eclipse.org/lemminx/releases/${LEMMINX_VERSION}/org.eclipse.lemminx-uber.jar lemminx.jar
RUN echo "${LEMMINX_SHA256}  lemminx.jar" | sha256sum -c - \
 && native-image -jar lemminx.jar -o lemminx

# Stage 2: the pre-commit hook image
FROM python:3.12-slim

RUN apt-get update && apt-get install -y git
COPY --from=lemminx /build/lemminx /usr/local/bin/lemminx
COPY requirements.txt requirements.txt
RUN pip install -r requirements.txt
COPY format.py /format.py

ENTRYPOINT [ "python3", "/format.py" ]
