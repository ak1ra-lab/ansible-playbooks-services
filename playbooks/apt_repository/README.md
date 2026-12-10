# apt_repository recipes

This directory manages third-party APT repositories with
`ak1ra_lab.general.apt_repository`. The role only manages the keyring, DEB822
source, pinning, and unattended-upgrades policy. Package installation and
`apt-mark hold` are explicit tasks in each playbook.

The legacy `playbooks/apt_install/` tree and the collection role were removed
with `ak1ra_lab.general 0.5.0`; this directory is now the only recipe tree for
third-party APT repositories.

## Requirements

`collections/requirements.yml` pins `ak1ra_lab.general 0.5.0`, which includes
the `apt_repository` role. Install the published set before running a recipe:

```shell
just collections-install
```

Use `just collections-install-local` only when developing against unpublished
collection changes. Do not add a sibling-checkout fallback to CI.

## Conventions

- One repository per playbook.
- `hosts: "{{ playbook_hosts | default('localhost') }}"` and `become: true`.
- `apt_repository_*` variables configure the repository.
- `apt_packages` installs packages after the repository is ready.
- `apt_hold_packages` applies `dpkg_selections: hold` after installation.
- Keep repository names and keyring destinations stable when the repository
  itself is unchanged, so replacing an older recipe is in-place.
- Do not put shared task or vars YAML below `playbooks/`: `just syntax` treats
  every `*.yml` below `playbooks/` as a playbook.
- Record the upstream documentation URL, key fingerprint, and last verification
  date in the playbook comments.

## Ported recipes

| Recipe | Repository | Packages | Notes |
| --- | --- | --- | --- |
| `adoptium` | Adoptium | repo only | Temurin JDK packages |
| `cloudflared` | Cloudflare | `cloudflared` | 2025 key rotation recorded |
| `deb-multimedia-org` | deb-multimedia | repo only | Key extracted from `.deb`; no package install |
| `elastic` | Elastic 9.x | repo only | Replaces `elastic-7x`; version variable |
| `gcloud` | Google Cloud SDK | `google-cloud-cli` | |
| `gitlab-ce` | GitLab CE | `gitlab-ce` | Key expiry updated |
| `gitlab-ee` | GitLab EE | `gitlab-ee` | Key expiry updated |
| `grafana` | Grafana | `grafana` | |
| `hashicorp` | HashiCorp | `packer`, `terraform` | Keyring `force: true` for key rotation |
| `jenkins` | Jenkins | `fontconfig`, `default-jre-headless`, `jenkins` | |
| `microsoft` | Microsoft | repo only | Per-release key selection |
| `mongodb` | MongoDB | repo only | `mongodb_version` defaults to 9.0 |
| `mysql` | MySQL | repo only | `mysql_release` defaults to 9.7-lts |
| `nginx-org` | nginx.org | repo only | Mainline is a commented URI alternative |
| `nginx-wtf` | n.wtf | `nginx-extras` | |
| `postgresql` | PGDG | repo only | `postgresql_version` defaults to 18 |
| `pve-no-subscription` | Proxmox VE | repo only | Kernel/ZFS pin at priority 500 |
| `smallstep` | Smallstep | `step-cli` | |
| `tailscale` | Tailscale | `tailscale` | |
| `virtualbox` | VirtualBox | repo only | `virtualbox_version` defaults to 7.2 |
| `vscode` | Visual Studio Code | repo only | Package `code` is available |
| `zrepl` | zrepl | `zrepl` | Package is held |

## GitLab Runner

| Recipe | Repository | Packages | Notes |
| --- | --- | --- | --- |
| `gitlab-runner` | `packages.gitlab.com/runner/gitlab-runner` | `gitlab-runner` | Same package for GitLab CE and EE; uses the GitLab packages key |

## First expansion batch

| Recipe | Repository | Packages |
| --- | --- | --- |
| `github-cli` | GitHub CLI | `gh` |
| `nodesource` | NodeSource 24.x | `nodejs` |
| `google-chrome` | Google Chrome | `google-chrome-stable` |
| `redis` | Redis | `redis-server`, `redis-tools` |
| `influxdata` | InfluxData | repo only; Telegraf/InfluxDB packages listed in comments |
| `php-sury` | Sury PHP | repo only; PHP packages listed in comments |
| `incus` | Zabbly Incus | `incus` |
| `mariadb` | MariaDB 11.8 | `mariadb-server`, `mariadb-client` |
| `opentofu` | OpenTofu | `tofu` |
| `nvidia-container-toolkit` | NVIDIA container toolkit | `nvidia-container-toolkit` |
| `microsoft-edge` | Microsoft Edge | `microsoft-edge-stable` |

## Additional recipes

| Recipe | Repository | Packages | Notes |
| --- | --- | --- | --- |
| `plenty-packages` | `pkgs.plenty.is` | repo only; `hyprmoncfg`, `spotifast`, `takt`, `tonepush`, `zapfast` listed in comments | Uses upstream `plenty.sources` and `plenty.gpg` names; `amd64` and `arm64` |

## Key audit

Verified on 2026-11-03 by downloading each key URL and checking the repository
`InRelease` or `Release.gpg` signature.

| Recipe | Finding |
| --- | --- |
| `cloudflared` | Key URL now serves `CC94 B39C 77AE 7342 A68B 8962 8A68 2D30 8D4E 5E73`. The previous `FBA8 C0EE...` key is only a co-signature. |
| `hashicorp` | Key URL now serves `D55C 0D1A C78A 8D81 26CB 631C FC9C A96A CA02 6560` (expires 2031-09-08). Existing old keyrings must be refreshed. |
| `gitlab-ce` / `gitlab-ee` | Fingerprint unchanged; expiry extended to 2028-02-06. |
| `microsoft` | Trixie uses `microsoft-2025.asc`; VSCode and Edge still use `microsoft.asc`. |
| Other recipes | Key fingerprints matched the existing comments. |

Re-audited on 2026-12-11 across Debian 12 (`bookworm`), Debian 13 (`trixie`),
and Ubuntu 22.04/24.04/26.04 (`jammy`/`noble`/`resolute`):

| Recipe | Fix |
| --- | --- |
| `virtualbox` | Fixed URI to `/virtualbox/debian` (Oracle publishes both Debian and Ubuntu suites under `/debian`; `/ubuntu` returns 404). |
| `nodesource` / `php-sury` | Matched keyring destination extensions to upstream formats (`nodesource.asc` is armored; `sury-php.gpg` is binary OpenPGP) so `apt` 2.x (`gpgv`) verifies them reliably. |
| `mariadb` / `mongodb` / `tailscale` | Replaced hardcoded `/debian` paths with distribution-aware URIs (and `main` vs `multiverse` component selection for MongoDB) to support Ubuntu targets. |
| `gitlab-ce` / `gitlab-ee` / `gitlab-runner` | Switched pinning and unattended-upgrades matching to `site: packages.gitlab.com`; Ubuntu 26.04 (`resolute`) repositories migrated to Pulp 3 and emit `Origin: Pulp 3`. |
| `jenkins` | Changed `apt_repository_components` from `['']` to `[]` so the flat `binary/` DEB822 stanza omits `Components:`. |
| `deb-multimedia-org` / `pve-no-subscription` | Added pre-role Debian distribution assertions (neither upstream publishes Ubuntu repositories). |

## Migration notes

Removed recipes:

- `debian-griffo-io`: the apt repository is now subscription-only.
- `helm-stable-debian`: the official Helm documentation recommends the binary
  or script installation; the apt repository is community-contributed.
- `nvidia-driver`: NVIDIA recommends the `cuda-keyring` package and a normal
  `apt install nvidia-open`; maintaining per-release key URLs is unnecessary.
- `pve-ceph-squid-enterprise` and `pve-ceph-squid-no-subscription`: Ceph Squid
  reached end-of-life in 2026-09; use the Ceph Tentacle recipes when they are
  added.
- `elastic-oss` / `elastic-oss-7x`: Elasticsearch OSS and Kibana OSS stop at
  7.x; the 8.x/9.x OSS repository only provides Logstash OSS and Beats. The
  recipe was removed to avoid presenting it as a complete OSS search stack.
- `caddy`: the official apt packages contain standard modules only; custom
  DNS plugins require a build from source. Use `playbooks/go_build/caddy-build.yml`.
- `kubernetes`: use Kubespray for cluster installation and lifecycle management.
- `pve-enterprise`: PVE manages its own enterprise source file; ordinary PVE
  users should use the no-subscription repository, which remains a recipe.
- `sing-box`: installation and configuration will be handled by a dedicated role.
- `spotify`: the `spotify-client` package installs its own keyring and legacy
  `spotify.list`, which conflicts with a separately managed `.sources` file.

- `elastic-7x` becomes `elastic` and defaults to 9.x. `elastic-7x` may never
  have been deployed in production; no cleanup task is included.
- `mongodb` now defaults to 9.0 and uses `server-9.asc`. 8.0 and 8.2 remain
  available through `mongodb_version`; both use `server-8.0.asc`.
- `mysql` defaults to the 9.7 LTS component. Override `mysql_release` to
  `8.4-lts` for the previous LTS.
- `hashicorp` re-downloads the keyring on every run so an old keyring cannot
  block `apt update` after the 2026 rotation.
- `deb-multimedia-org` extracts the keyring from the package instead of
  installing `deb-multimedia-keyring`. The package and the global
  `trusted.gpg.d` key are no longer created by this recipe.

## Remaining backlog

Not implemented yet; each needs its own key and `InRelease` verification:

- RabbitMQ (Erlang and Server repositories; separate plays)
- Proxmox Ceph Tentacle (enterprise and no-subscription variants)
- Zabbix
- Vector
- CrowdSec
- Datadog
- Wazuh
- Teleport
- ZeroTier
- NetBird
- Syncthing
- 1Password
- Signal Desktop
- WineHQ
- Sublime Text
- OpenSearch (the currently published key URL does not verify the repository)
- ClickHouse
- Pulumi
- Percona
- Cilium

Deferred because the current repository does not cover trixie:

- Azure CLI: only a `bookworm` suite is published.

Not planned:

- PPAs: the role intentionally leaves them to `add-apt-repository`.
- AWS CLI: no official APT repository.
- Docker CE: already owned by the `docker` role.
- Kubernetes: use Kubespray.
- Proxmox VE enterprise repository: managed by PVE itself.
- Spotify: the client package manages its own repository and keyring.
- Prometheus: no official APT repository.
