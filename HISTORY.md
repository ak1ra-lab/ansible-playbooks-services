# History

This repository was created on 2026-10-30 as `ansible-playbooks-services`,
extracted from three collection repositories with
[`git filter-repo`](https://github.com/newren/git-filter-repo). The source
repositories were not modified. The history was curated into three commits:
network playbooks, certificate playbooks plus the acme-dns helper, and the
certbot composition plus project tooling. Non-functional commits (typo fixes,
prefix changes, and formatting) are squashed.

On 2026-11-03 the former `ansible-playbooks-infra` playbook project was merged
back into this repository. The merge preserved the infra commit history and
brought in its Debian/Docker profiles, `apt_repository` recipes, `go_build`
recipes, release-download playbook, and operator scripts. The repository name
remains historical; the content is now the unified ak1ra-lab playbook project.

## Initial services sources

### `ansible-collection-network`

- Branch: `dev`
- Last source commit: `6309462`
- Extracted path: `playbooks/` -> `playbooks/`

### `ansible-collection-certificate`

- Branch: `master`
- Last source commit: `a7143fb`
- Extracted paths: `playbooks/` -> `playbooks/` and `scripts/`

### `ansible-collection-general` (services helper)

- Branch: `dev`
- Last source commit: `8e1b84c`
- Extracted path: `scripts/acme-dns-register.sh` -> `scripts/acme-dns-register.sh`

Untracked secrets and local inventory files were not copied.

## Initial infra source

`ansible-playbooks-infra` was created on 2026-10-30 from the collection content
at `ansible-collection-general` commit `8e1b84c`. The extraction used
`git filter-repo`; the source repository was not modified. Its history was
curated into two commits, so formatting, prefix, and other non-functional
changes are squashed.

Only tracked paths were extracted:

- `playbooks/apt_install/`
- `playbooks/debian-base-defaults.yml`
- `playbooks/debian-base-vps.yml`
- `playbooks/docker-defaults.yml`
- `playbooks/docker-vps.yml`
- `playbooks/go_build/`
- `playbooks/github_releases/python-build-standalone.yml`
- `scripts/python-build-standalone.sh`

The `apt_install` recipes were originally imported into
`ansible-collection-general` from `ak1ra-lab/selfhosted-server` without their
earlier history, so neither repository carries the pre-import history.

## Merge

The infra history was merged from the `apt_repository` branch at `90f048d`,
which already contained the infra `master` history. Its final commits replaced
the legacy `playbooks/apt_install/` tree with `playbooks/apt_repository/` and
documented the migration. The merge commit records both histories; use
`git log --graph` when the split period matters.

## Backup

The previous `ansible-playbooks` repository is archived at commit
`d8cc252e8eda45985f008f2ea6b5c6849ad8dce0` (created 2026-10-30) and in the
matching bundle `ansible-playbooks-initial-split-2026-10.bundle`.
