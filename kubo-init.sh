#!/bin/sh
# Plan 062: Nila's own IPFS server. Runs as the ipfs user on every start, after the image's start_ipfs has made the
# repo (IPFS_PROFILE=server: no dialing of private addresses). Only what we pin is served (NoFetch).
set -e
ipfs config --json Gateway.NoFetch true
# No /routing/v1 on the gateway: we are not a public routing service.
ipfs config --json Gateway.ExposeRoutingAPI false
ipfs config --json Swarm.ConnMgr.LowWater 50
ipfs config --json Swarm.ConnMgr.HighWater 100
ipfs config Provide.Strategy pinned
# The RPC API (:5001) writes: with IPFS_API_TOKEN set, only the node's bearer token may call the four paths it uses.
if [ -n "$IPFS_API_TOKEN" ]; then
  ipfs config --json API.Authorizations "{\"node\":{\"AuthSecret\":\"bearer:$IPFS_API_TOKEN\",\"AllowedPaths\":[\"/api/v0/block/put\",\"/api/v0/pin/rm\",\"/api/v0/pin/ls\",\"/api/v0/id\"]}}"
else
  ipfs config --json API.Authorizations '{}'
fi
# The swarm address other IPFS servers dial, e.g. ["/ip4/<provider ip>/tcp/<provider port>"] once the lease is up.
ipfs config --json Addresses.AppendAnnounce "${IPFS_ANNOUNCE:-[]}"
