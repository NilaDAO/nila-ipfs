# nila-ipfs

Nila's own IPFS server: [Kubo](https://github.com/ipfs/kubo) with Nila's settings, run as its own Akash deployment.
It keeps the field records whose sha256 is on chain (Polygon `NilaLandTitle.recordHashFor`, Stellar `land_title`).
Each record is stored as one raw block, so its CID is the CIDv1 (raw, sha2-256) of that hash, and anyone can fetch it
by the hash alone and check it.

| File | What it does |
|---|---|
| `Dockerfile` | `ipfs/kubo:v0.43.2` + `kubo-init.sh`, profile `server`, telemetry off |
| `kubo-init.sh` | On every start: gateway serves only what is pinned (`NoFetch`), small connection limits, provides pinned blocks; the RPC API locked to one bearer token (`IPFS_API_TOKEN`) and four paths (`block/put`, `pin/rm`, `pin/ls`, `id`); swarm address to announce (`IPFS_ANNOUNCE`) |
| `akash_SDL.yml` | The deployment: Kubo (1 Gi persistent volume, swarm port 4001 TCP + UDP) and a Caddy proxy that takes both names on port 80 (Akash gives a service one web port): `ipfs.nila.land` → gateway, `ipfs-api.nila.land` → API |

## Ports

| Port | | Who |
|---|---|---|
| 8080 | gateway, read-only | anyone: the app, public gateways |
| 5001 | RPC API, token only | the node (`IPFS_API_URL`, `IPFS_API_TOKEN`) |
| 4001 | swarm | other IPFS servers |

## Build and deploy

```sh
docker build --platform linux/amd64 -t blockchainforcommons/nila:kubo_v0.43.2-1 .
docker push blockchainforcommons/nila:kubo_v0.43.2-1
```

Then deploy `akash_SDL.yml` with a fresh `IPFS_API_TOKEN` (never in git), point the Cloudflare CNAMEs `ipfs.nila.land`
and `ipfs-api.nila.land` at the lease's ingress, set `IPFS_ANNOUNCE` to the provider's IP and the port it maps 4001 to,
and update the deployment.

The node side (pinning, the back-fill of existing records) lives in nila-sensing (`services/ipfs.py`,
`scripts/kubo_backfill.py`). Plan: nila-integrations `plans/062-own-ipfs-node-kubo.md`.

## Local

```sh
docker build -t nila-kubo:dev .
docker run -d --name nila-kubo -p 127.0.0.1:5001:5001 -p 127.0.0.1:5088:8080 nila-kubo:dev daemon --migrate=true --offline
```

The demo stack (nila-integrations `scripts/demo-stack.sh`) builds and runs it this way.

License: MIT.
