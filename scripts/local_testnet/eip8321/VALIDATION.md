# Validation record

## Task 3: Kurtosis Lighthouse <-> Prysm on Gloas, 2026-12-08

`gloas/lh-gloas-prysm.yaml` on the `lukassta/heze-devnets` Gloas network: minimal preset, Gloas
at genesis, EIP-8321 (Keccak-256) at epoch 1, fork version `0xe8321038`, ethrex
`heze-devnet-2`, ethereum-package `a4f2204`. Checked with `check_interop.py`.

Images:

- Lighthouse: `ghcr.io/cactusdd/lighthouse:eip8321-gloas` (`v8.4.0-rc.1-14594b1`,
  `eip8321-unstable` branch), as both beacon node and validator client.
- Prysm: `ghcr.io/humantvis/prysm-beacon` / `prysm-validator`
  `sha-56861505f03218937aa7931f8f047dd7afdda139`.

Result: `ALL CHECKS PASSED`.

| | |
| --- | --- |
| Head / finalized slot (both clients) | 441 / 53 |
| Blocks | 431 (3 missed) |
| Proposers | Lighthouse 236, Prysm 195 |
| Hash-chain reveals | 407 (Lighthouse 224, Prysm 183), all `keccak256(DST || reveal) == commitment` |
| Legacy BLS RANDAO blocks | 24 (before registrations activate) |
| Registrations | 256, of which 216 included by the other client |

Before this run: all EF tests pass with `v1.7.0-beta.5` plus the `v1.7.0-eip8321.2` EIP-8321
vectors (minimal and mainnet), `make test-{beacon-chain,http-api,op-pool,network}-eip8321`
pass, and `eip8321-sim` finalizes.

## Kurtosis Lighthouse <-> Prysm, 2026-11-16

`network_params_interop.yaml`: 2 × Lighthouse and 2 × Prysm beacon nodes, each with its
own validator client (64 keys) and Geth `heze-devnet-2-66af2fe`; minimal preset, Heze at
genesis, EIP-8321 at epoch 4 with fork version `0xe8321101`. Started with
`./start_interop.sh -l -b false`, checked with `check_interop.py --params`.

Images:

- Lighthouse: `eip8321-interop` branch, built `--features portable,spec-minimal`.
- Prysm: `Humantvis/prysm@eip-8321-heze` (80eff90), built with
  `go build -tags minimal ./cmd/beacon-chain ./cmd/validator` on an Ubuntu 24.04 base,
  with the binaries at `/beacon-chain` and `/app/cmd/validator/validator`.

| Run | Lighthouse build | Result |
| --- | --- | --- |
| 1 | `eip8321-fixes` (9549885) | 132 slots after the fork, 0 missed, all nodes agreed on every slot and finalized epoch 18; 256 registrations, 107 hash-chain reveals (57 Lighthouse, 50 Prysm). **But** Lighthouse logged `Failed to subscribe … randao_commitment_registration … NotAllowed` and `NoPeersSubscribedToTopic`: every node only included its own validators' registrations. |
| 2 | + subscription whitelist fix | Lighthouse → Prysm registrations crossed over gossip (a Prysm block included 28 Lighthouse registrations). Lighthouse dropped every Prysm registration: `Unknown gossipsub topic`. |
| 3 | + topic parser fix | 67 slots after the fork, 0 missed, all nodes agreed on every slot and finalized epoch 10; 256 registrations, 128 of them included by a proposer of the other client; 43 reveals (23 Lighthouse, 20 Prysm). Each Lighthouse node processed 192 gossip registrations (128 from Prysm, 64 from the other Lighthouse node). No gossip penalties or decode errors on either client. |

`check_interop.py` verified for every canonical block from the fork on:
`BLAKE3("HASH_CHAIN_RANDAO" || reveal)` equals the previous commitment, no reveal before
`COMMITMENT_REGISTRATION_DELAY`, point-at-infinity `randao_reveal` on the hash-chain path,
zero reveal with a BLS reveal on the legacy path, and identical block roots on all nodes.

Known, not EIP-8321 specific: Prysm logs that it does not recognise `SLOT_DURATION_MS_HEZE`
and `MIN_BLOB_DATA_RETENTION_MS` in the generated config, and does not list the
`EIP8321_*` keys in `/eth/v1/config/spec` (the checker reads the fork from
`/eth/v1/config/fork_schedule`). Dora cannot decode EIP-8321 blocks.
