# Plan 062: Kubo with Nila's settings (kubo-init.sh). Image: blockchainforcommons/nila:kubo_v0.39.0 (linux/amd64), from this repo.
FROM ipfs/kubo:v0.39.0
ENV IPFS_PROFILE=server
COPY kubo-init.sh /container-init.d/010-nila.sh
