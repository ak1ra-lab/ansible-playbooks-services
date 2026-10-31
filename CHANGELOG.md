# Changelog

All notable changes to this project are documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to
[Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

### Changed

- `just collections-install-local` now installs the sibling general,
  certificate and network checkouts in dependency order with `--force` and lets
  Galaxy resolve the dependencies declared in their `galaxy.yml` files. The
  separate `collections/requirements-deps.yml` file is no longer needed.
- The `distlib` development dependency was removed; the collections'
  `galaxy.yml` files use `build_ignore`, not the legacy `manifest` key.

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
