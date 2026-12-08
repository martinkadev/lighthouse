#!/usr/bin/env bash
# Download the published EIP-8321 (Gloas + Keccak-256) fixtures into consensus-spec-tests.
#
# Only the `eip8321` fork directory is extracted. Every other fork uses the official
# consensus-spec-tests release from the Makefile, so run `make` in this directory first.
set -euo pipefail

preset=${1:?Usage: download_eip8321_vectors.sh mainnet|minimal}
case "$preset" in
    mainnet) checksum=6724a7252df0900542af87b5d133d998a8987c75c9489179f30ac567bc4abe3b ;;
    minimal) checksum=d6df3ccb66bf0d2e4cb14ef4fd3c3ea7e404a8c81f3a261c11e90866d388aa1f ;;
    *) echo "Unsupported preset: $preset" >&2; exit 1 ;;
esac

base_url=https://github.com/lukassta/consensus-specs/releases/download/v1.7.0-eip8321.2
output_dir=$(cd "$(dirname "$0")" && pwd)/consensus-spec-tests
archive_dir=$(mktemp -d)
trap 'rm -rf "$archive_dir"' EXIT
mkdir -p "$output_dir"

curl --fail --location --show-error --retry 3 \
    "$base_url/$preset.tar.gz" -o "$archive_dir/$preset.tar.gz"
echo "$checksum  $archive_dir/$preset.tar.gz" | sha256sum --check
rm -rf "$output_dir/tests/$preset/eip8321"
tar -xzf "$archive_dir/$preset.tar.gz" -C "$output_dir" "tests/$preset/eip8321"
# Fail early if a release layout change would silently skip all EIP-8321 cases.
test -d "$output_dir/tests/$preset/eip8321"
