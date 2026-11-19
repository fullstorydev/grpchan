#!/usr/bin/env bash

set -e

cd $(dirname $0)

if [[ -z "$PROTOC_VERSION" ]]; then
  echo "Set PROTOC_VERSION env var to indicate the version to download" >&2
  exit 1
fi
PROTOC_OS="$(uname -s)"
PROTOC_ARCH="$(uname -m)"
case "${PROTOC_OS}" in
  Darwin) PROTOC_OS="osx" ;;
  Linux) PROTOC_OS="linux" ;;
  *)
    echo "Invalid value for uname -s: ${PROTOC_OS}" >&2
    exit 1
esac

# Release assets name 64-bit ARM "aarch_64", which uname reports as "arm64"
# (macOS) or "aarch64" (Linux).
case "${PROTOC_ARCH}" in
  arm64|aarch64) PROTOC_ARCH="aarch_64" ;;
esac

PROTOC="${PWD}/.tmp/protoc/bin/protoc"

if [[ "$(${PROTOC} --version 2>/dev/null)" != "libprotoc ${PROTOC_VERSION}" ]]; then
  rm -rf ./.tmp/protoc
  mkdir -p .tmp/protoc
  curl -L "https://github.com/google/protobuf/releases/download/v${PROTOC_VERSION}/protoc-${PROTOC_VERSION}-${PROTOC_OS}-${PROTOC_ARCH}.zip" > .tmp/protoc/protoc.zip
  pushd ./.tmp/protoc && unzip protoc.zip && popd
  touch -c ./.tmp/protoc/bin/protoc
fi
