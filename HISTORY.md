# History

This repository was created on 2026-10-30 from content in three collection
repositories. The initial extraction used
[`git filter-repo`](https://github.com/newren/git-filter-repo); the source
repositories were not modified. The history was then curated into three
commits: network playbooks, certificate playbooks plus the acme-dns helper,
and the certbot composition plus project tooling. Non-functional commits
(typo fixes, prefix changes, and formatting) are squashed.

## Sources

### `ansible-collection-network`

- Branch: `dev`
- Last source commit: `6309462`
- Extracted path: `playbooks/` -> `playbooks/`

### `ansible-collection-certificate`

- Branch: `master`
- Last source commit: `a7143fb`
- Extracted paths: `playbooks/` -> `playbooks/` and `scripts/`

### `ansible-collection-general`

- Branch: `dev`
- Last source commit: `8e1b84c`
- Extracted path: `scripts/acme-dns-register.sh` -> `scripts/acme-dns-register.sh`

Untracked secrets and local inventory files were not copied.

## Backup

The previous `ansible-playbooks` repository is archived at commit
`d8cc252e8eda45985f008f2ea6b5c6849ad8dce0` (created 2026-10-30) and in the
matching bundle `ansible-playbooks-initial-split-2026-10.bundle`.
