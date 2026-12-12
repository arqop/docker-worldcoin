# ARQOP Worldcoin Core image

[![Image build](https://github.com/arqop/docker-worldcoin/actions/workflows/publish.yml/badge.svg)](https://github.com/arqop/docker-worldcoin/actions/workflows/publish.yml)

This repository builds and publishes `ghcr.io/arqop/worldcoin` for `linux/amd64` from the pinned ARQOP Core fork [`arqop/worldcoin`](https://github.com/arqop/worldcoin). The Dockerfile pins the source commit and verifies its codeload archive SHA-256.

The current package version is `0.17.1-arqop1` and is published as both `:0.17.1-arqop1` and `:latest`. The daemon's P2P subversion remains `/WorldcoinCore:0.17.1/` to match the network protocol. OCI source and revision labels identify the ARQOP Worldcoin source commit; `io.arqop.build-recipe` and `io.arqop.build-revision` identify this image recipe separately.

The image builds the daemon and CLI on Ubuntu 24.04 with wallet support, disables the GUI, tests, benchmarks, and UPnP, retains the upstream COPYING notice, checks runtime shared-library links, line-buffers daemon output, and runs as UID/GID 10001.

## Compose

`compose.yaml` is a service fragment for Elias's `/mnt/disk6/arqop/compose.yaml`. It publishes only Worldcoin P2P TCP 11081. RPC TCP 11082 is private to the shared Zetacoin RPC backend network and is reachable by Miningcore. The node reads settings and credentials from the mounted `worldcoin.conf`.

Copy `worldcoin.conf.example` to `worldcoin-data/worldcoin.conf`, set unique RPC credentials, and create the data directory before starting the service. Never commit `worldcoin-data`; it contains the node wallet and chain state.
