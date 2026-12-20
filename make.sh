#!/bin/bash

set -euxo pipefail

# Build the container image. The Dockerfile downloads the pinned LemMinX jar
# and turns it into a statically linked native image binary.
docker buildx build -t lemminx-pre-commit-hook:test --load .

# Test it the way pre-commit runs it
./test/test.sh lemminx-pre-commit-hook:test

# invoke like this
# docker run --rm -it -v "$(pwd):/src" --workdir /src lemminx-pre-commit-hook:test Format.xml
