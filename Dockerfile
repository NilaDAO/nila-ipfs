# Plan 062: Kubo with Nila's settings (kubo-init.sh). Image: blockchainforcommons/nila:kubo_v0.43.2 (linux/amd64), from this repo.
FROM ipfs/kubo:v0.43.2
ENV IPFS_PROFILE=server
# No usage data sent to Kubo's makers.
ENV IPFS_TELEMETRY=off
COPY kubo-init.sh /container-init.d/010-nila.sh
