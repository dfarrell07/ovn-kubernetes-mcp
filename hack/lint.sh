#!/usr/bin/env bash
VERSION=v2.11.3
extra_flags=""
if [ "$#" -ne 1 ]; then
  if [ "$#" -eq 2 ] && [ "$2" == "fix" ]; then
    extra_flags="--fix"
  else
    echo "Expected command line argument - container runtime (docker/podman) got $# arguments: $*"
    exit 1
  fi
fi

# Create cache directory if it doesn't exist
mkdir -p ${HOME}/.cache/golangci-lint

$1 run --security-opt label=disable --rm \
  -v "${HOME}"/.cache/golangci-lint:/cache -e GOLANGCI_LINT_CACHE=/cache \
  -v "$(pwd)":/app -w /app -e GO111MODULE=on docker.io/library/golang:1.25 \
	sh -c "go install github.com/golangci/golangci-lint/v2/cmd/golangci-lint@${VERSION} && \
	golangci-lint run --verbose \
	--timeout=15m0s ${extra_flags}" && \
	echo "lint OK!"
