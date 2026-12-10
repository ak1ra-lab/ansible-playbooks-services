# Changelog

All notable changes to this project are documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to
[Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

### Added

- A `playbooks/apt_repository/` tree with 34 recipes replacing the former
  `apt_install` tree and adding the expansion batch, including
  `gitlab-runner`. Each recipe composes
  `ak1ra_lab.general.apt_repository` and keeps package installation and holds
  as inline playbook tasks.
- `playbooks/apt_repository/README.md` with the package matrix, keyring audit,
  migration notes, and remaining expansion backlog.
- `playbooks/certspotter.yml`, `playbooks/mihomo_client_tproxy.yml`,
  `playbooks/github_releases/spotifast.yml`, and `playbooks/syncplay_server.yml`.
- Optional Apprise 2.x provisioning in `playbooks/certbot.yml`,
  `playbooks/certspotter.yml`, and `playbooks/mihomo_server_certbot.yml`.
- `just secret-scan` recipe to scan the `master` and `dev` branches with
  `trufflehog` while skipping private inventory branches.

### Changed

- Merged the former `ansible-playbooks-infra` project into this repository,
  preserving its commit history. The Debian/Docker profiles, `go_build` and
  `github_releases` recipes, and `scripts/python-build-standalone.sh` now live
  alongside the network and certificate playbooks.
- Removed the `just run` wrapper. Run `ansible-playbook` directly from the
  repository root. The tracked example inventory is now a single neutral
  local-connection host in `inventory/hosts.example.yml`; real inventory files
  under `inventory/` remain ignored.
- `collections/requirements.yml` now pins the published
  `ak1ra_lab.general` `0.6.0`, `ak1ra_lab.network` `0.6.0`,
  `ak1ra_lab.certificate` `0.3.0`, and `ak1ra_lab.services` `0.1.0`.
- `just collections-install-local` installs the sibling general, certificate,
  network, and services checkouts in dependency order with `--force` and lets
  Galaxy resolve the dependencies declared in their `galaxy.yml` files. The
  separate `collections/requirements-deps.yml` file is no longer needed.
- The mihomo server's generated client-node artifact is now
  `config/client_outbounds/<host>.proxies.yml` (previously `.yaml`), matching
  the controller-artifact `.yml` convention. Update local
  `mihomo_client_selfhost_files` entries; existing `.yaml` files are not
  renamed automatically.
- The `distlib` development dependency was removed; the collections'
  `galaxy.yml` files use `build_ignore`, not the legacy `manifest` key.

### Removed

- `debian-griffo-io`: the apt repository is now subscription-only.
- `helm-stable-debian`: the official Helm documentation recommends binary or
  script installation; the apt repository is community-contributed.
- `nvidia-driver`: NVIDIA recommends the `cuda-keyring` package and a normal
  `apt install nvidia-open`; maintaining per-release key URLs is unnecessary.
- `pve-ceph-squid-enterprise` and `pve-ceph-squid-no-subscription`: Ceph Squid
  reached end-of-life in 2026-09.
- `elastic-oss` and `elastic-oss-7x`: Elasticsearch OSS and Kibana OSS stop at
  7.x; the 8.x/9.x OSS repository only provides Logstash OSS and Beats.
- `caddy`: official apt packages only include standard modules; use the
  `go_build/caddy-build.yml` recipe for custom plugins.
- `kubernetes`: use Kubespray for cluster installation and lifecycle management.
- `pve-enterprise`: PVE manages its own enterprise source file; normal PVE
  users use the retained `pve-no-subscription` recipe.
- `sing-box`: installation and configuration will be handled by a dedicated role.
- `spotify`: the `spotify-client` package installs its own keyring and legacy
  `spotify.list`, which conflicts with a separately managed `.sources` file.
- The legacy `playbooks/apt_install/` tree, now that `ak1ra_lab.general 0.5.0`
  removes the `apt_install` role.

## [0.1.0] - 2026-10-30

### Added

- Initial `ansible-playbooks-services` playbook project, extracted from the
  filtered network, certificate and general collection histories.
- Network entry points for `cloud_init`, `mihomo_client`, `mihomo_install`,
  `mihomo_server`, `netplan_static`, `systemd_bridge`, `systemd_netns` and
  `systemd_resolved`.
- Certificate entry points for `acme-dns` and `certbot`, plus the thin
  `mihomo_server_certbot.yml` composition.
- `scripts/acme-dns-register.sh` with a tracked `acme-dns-register.env.example`
  and ignored local credentials.
- Example inventory with the underscore group names and documentation
  addresses; mihomo server/client group vars for generated credentials and
  client artifacts.
- `collections/requirements.yml` pinning `ak1ra_lab.network` to `0.4.0` and
  `ak1ra_lab.certificate` to `0.1.0`, plus
  `collections/requirements-deps.yml` for local collection checkouts.
- Initial `ansible-playbooks-infra` playbook project, extracted from the
  archived `ansible-playbooks` repository and the filtered
  `ansible-collection-general` history.
- All 32 `apt_install` recipes, the `debian_base` and Docker profiles, the 8
  `go_build` recipes, and `github_releases/python-build-standalone.yml`.
- `scripts/python-build-standalone.sh` as a standalone bootstrap alternative
  to the playbook.
- Infra example inventory with documentation addresses and the `debian` and
  `docker` groups; `localhost` remains implicit.
- `collections/requirements.yml` pinning `ak1ra_lab.general` to `0.4.0`, plus
  `collections/requirements-deps.yml` for local collection checkouts.
- `uv`/`just` tooling, production-profile `ansible-lint`, recursive syntax
  checks, and a GitHub Actions CI workflow.

### Changed

- `mihomo_server.yml` is a manual-TLS wrapper over `mihomo_install` and
  `mihomo_server`; certbot orchestration moved to the separate
  `mihomo_server_certbot.yml` composition.
- Certbot-managed TLS source paths and the mihomo renewal hook are inventory
  data in `group_vars/mihomo_server.yml`, not playbook pre-tasks or a local
  template.
- Playbooks are consumers of the `ak1ra_lab` collection libraries; reusable
  role and plugin logic stays in the collection repositories.
- The local collection overlay installed the sibling `ak1ra_lab.general`
  checkout with `--no-deps` and is explicitly not used by CI or releases.
