#!/usr/bin/env bash
# Generate Gloas/Keccak vectors from the exact course-spec tag; never use Heze fixtures.
set -euo pipefail
preset=${1:?Usage: generate_eip8321_vectors.sh mainnet|minimal}
case "$preset" in mainnet|minimal) ;; *) echo "Unsupported preset: $preset" >&2; exit 1 ;; esac
script_dir=$(cd "$(dirname "$0")" && pwd)
source_dir=${EIP8321_SPEC_SOURCE:-$script_dir/.eip8321-specs-gloas}
output_dir=${EIP8321_TEST_VECTORS:-$script_dir/consensus-spec-tests/tests}
uv_bin=${EIP8321_UV:-uv}
spec_commit=ab56a699242352232ead836432affdb7896b6214
for directory in "$source_dir" "$output_dir"; do
    case "$directory" in /*) ;; *) echo "Spec and vector directories must be absolute" >&2; exit 1 ;; esac
done
if [ ! -e "$source_dir" ]; then
    git clone --depth 1 --branch v1.7.0-eip8321.2 https://github.com/lukassta/consensus-specs.git "$source_dir"
fi
test "$(git -C "$source_dir" rev-parse HEAD)" = "$spec_commit"
patch="$script_dir/eip8321-mainnet-generator.patch"
if git -C "$source_dir" apply --unidiff-zero --check "$patch" 2>/dev/null; then
    git -C "$source_dir" apply --unidiff-zero "$patch"
else
    git -C "$source_dir" apply --unidiff-zero --reverse --check "$patch"
fi
# Reject any additional spec edits: these vectors are the independent consensus oracle.
expected_status=" M tests/core/pyspec/eth_consensus_specs/test/eip8321/sanity/test_blocks.py"
test "$(git -C "$source_dir" status --porcelain --untracked-files=normal)" = "$expected_status"
printf '%s  %s\n' d9346003030697990fc394f00b4ae99f9419950482ab697b52e854ada1193f3e "$source_dir/tests/core/pyspec/eth_consensus_specs/test/eip8321/sanity/test_blocks.py" | sha256sum --check
cd "$source_dir"
"$uv_bin" sync --locked --extra test
"$uv_bin" run python -m pysetup.generate_specs --all-forks
mkdir -p "$output_dir"
"$uv_bin" run pytest -n 4 --dist=worksteal --fork=eip8321 --preset="$preset" \
    --reftests --reftests-output="$output_dir" \
    tests/core/pyspec/eth_consensus_specs/test/eip8321 \
    tests/core/pyspec/eth_consensus_specs/test/phase0/epoch_processing/test_process_randao_mixes_reset.py \
    tests/core/pyspec/eth_consensus_specs/test/gloas/block_processing/test_process_execution_payload_bid.py
test -d "$output_dir/$preset/eip8321"
