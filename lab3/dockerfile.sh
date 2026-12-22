#!/usr/bin/env bash
set -euo pipefail
# Меняем только окружение запуска, сборка C++ остаётся из lab2.
case ${1:-slim} in
  full) sed 's/^FROM debian:12.12-slim$/FROM buildpack-deps:bookworm/' lab2/Dockerfile ;;
  slim) sed '/^FROM debian:12.12-slim$/,$ s/apt-get update \&\&/apt-get update \&\& apt-get -y upgrade \&\&/' lab2/Dockerfile ;;
  *) exit 2 ;;
esac
