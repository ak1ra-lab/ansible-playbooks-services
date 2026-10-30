# History

This repository was created on 2026-10-30 from the collection content at
`ansible-collection-general` commit `8e1b84c`. The extraction used
[`git filter-repo`](https://github.com/newren/git-filter-repo); the source
repository was not modified. The repository history was then curated into two
commits, so formatting, prefix, and other non-functional changes are squashed.

The `apt_install` recipes were originally imported into
`ansible-collection-general` from `ak1ra-lab/selfhosted-server` without their
earlier history. This repository therefore does not carry the pre-import
history.

## Source

- Repository: `ansible-collection-general`
- Branch: `dev`
- Commit: `8e1b84cd790be2d53b2fb3603d5e161d5621756e` (`8e1b84c`,
  `chore(agents): ignore local plans`, 2026-10-29)

## Filtered content

Only tracked paths were extracted:

- `playbooks/apt_install/`
- `playbooks/debian-base-defaults.yml`
- `playbooks/debian-base-vps.yml`
- `playbooks/docker-defaults.yml`
- `playbooks/docker-vps.yml`
- `playbooks/go_build/`
- `playbooks/github_releases/python-build-standalone.yml`
- `scripts/python-build-standalone.sh`

Operational files that belong to the services repository, obsolete tooling,
and untracked/local files were not copied. Collection release tags were not
carried over.

## Backup

The previous `ansible-playbooks` repository was archived and backed up as the
bundle `ansible-playbooks-initial-split-2026-10.bundle` (source commit
`d8cc252e8eda45985f008f2ea6b5c6849ad8dce0`, created 2026-10-30).
