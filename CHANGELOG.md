# Changelog

All notable changes to this project are documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to
[Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

### Changed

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
