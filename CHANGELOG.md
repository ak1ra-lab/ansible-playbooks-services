# Changelog

All notable changes to this project are documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to
[Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

### Added

- A parallel `playbooks/apt_repository/` tree with 22 recipes ported from
  `apt_install` and 12 new vendor repositories, including `gitlab-runner`. Each
  recipe composes `ak1ra_lab.general.apt_repository` and keeps package
  installation and holds as inline playbook tasks.
- `playbooks/apt_repository/README.md` with the package matrix, keyring audit,
  migration notes, and remaining expansion backlog.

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
- The same deprecated recipes were removed from the legacy `apt_install` tree
  as well, except `kubernetes`, which only existed in `apt_repository`.

### Changed

- The legacy `apt_install` comments now record the 2025 Cloudflare key, the
  2026 HashiCorp key rotation, the GitLab key expiry, and the sing-box pin
  mismatch discovered during the keyring audit.
- `just collections-install-local` now installs the sibling
  `ak1ra_lab.general` checkout with `--force` and lets Galaxy resolve the
  dependencies declared in its `galaxy.yml`. The separate
  `collections/requirements-deps.yml` file is no longer needed.
- The `distlib` development dependency was removed; `galaxy.yml` uses
  `build_ignore`, not the legacy `manifest` key.

## [0.1.0] - 2026-10-30

### Added

- Initial `ansible-playbooks-infra` playbook project, extracted from the
  archived `ansible-playbooks` repository and the filtered
  `ansible-collection-general` history.
- All 32 `apt_install` recipes, the `debian_base` and Docker profiles, the 8
  `go_build` recipes, and `github_releases/python-build-standalone.yml`.
- `scripts/python-build-standalone.sh` as a standalone bootstrap alternative
  to the playbook.
- Example inventory with documentation addresses and the `debian` and `docker`
  groups; `localhost` remains implicit.
- `collections/requirements.yml` pinning `ak1ra_lab.general` to `0.4.0`, plus
  `collections/requirements-deps.yml` for local collection checkouts.
- `uv`/`just` tooling, production-profile `ansible-lint`, recursive syntax
  checks, and a GitHub Actions CI workflow.

### Changed

- Playbooks are now consumers of the `ak1ra_lab` collection libraries; reusable
  role and plugin logic stays in the collection repositories.
- The local collection overlay installs the sibling `ak1ra_lab.general`
  checkout with `--no-deps` and is explicitly not used by CI or releases.
