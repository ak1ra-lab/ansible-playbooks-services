# Contributing

Contributions to the infrastructure playbooks are welcome. Read
[AGENTS.md](AGENTS.md) for the repository rules and the
[Code of Conduct](CODE_OF_CONDUCT.md) before opening an issue or pull request.

This repository is a playbook project. Reusable role, module, filter, and
lookup behavior belongs in the corresponding `ak1ra_lab` collection, not here.

## Local setup

Requirements:

- `uv`
- `just`
- Go on the host used for `go_build` recipes (optional otherwise)
- `jq`, `tar`, and `curl` or `wget` for `scripts/python-build-standalone.sh`
  (optional)

Create the controller environment and install the pinned collections:

```shell
uv sync --locked --no-dev --group lint
just collections-install
```

For local collection co-development, install the sibling checkout instead:

```shell
just collections-install-local
# or
GENERAL_COLLECTION=/path/to/ansible-collection-general just collections-install-local
```

Local mode is only for development. It installs the local
`../ansible-collection-general` checkout with `--force`; Galaxy resolves the
dependencies declared in that checkout's `galaxy.yml`. Do not use it in CI,
release workflows, or committed requirements.

## Running a playbook

Pass the path under `playbooks/` without `.yml`:

```shell
just run apt_repository/grafana
just run apt_install/grafana   # legacy 0.4.0 role
just run docker-vps
just run go_build/caddy-build
```

Use `playbook_hosts` to target an inventory group or host:

```shell
just run apt_repository/grafana -e playbook_hosts=debian
just run apt_install/grafana -e playbook_hosts=debian
just run docker-vps -e playbook_hosts=docker
```

`localhost` is the default. Be careful with `become`: most recipes modify apt
configuration or install packages on the target.

## Checks

Run the local checks before committing:

```shell
just lint
just syntax
just all
```

`just lint` runs `ansible-lint` with the production profile. `just syntax`
recurses over every YAML playbook under `playbooks/`. CI runs the equivalent
commands after installing `collections/requirements.yml` from Galaxy.

For a documentation-only change, `just lint` and `just syntax` are still cheap
and catch YAML or inventory mistakes. If you touch `scripts/`, run the script's
own `bash -n` check as well.

## Adding or changing a recipe

- Keep the existing path and name unless a rename is unavoidable; the recipes
  are used from muscle memory and from other automation.
- Compose an existing collection role rather than copying its tasks.
- Use FQCNs and keep `playbook_hosts` overridable.
- Keep secrets and real host data out of the repository.
- If a recipe needs new role behavior, open the change in the collection
  repository first.
- Preserve relative imports such as the Docker playbooks importing the Debian
  base profiles.

## Commits and pull requests

Keep commits focused and explain behavior changes in the body. Do not include
generated collections, local inventories, credentials, `.env` files, or editor
state. A pull request should state which recipes were run or at least
syntax-checked and whether a collection change is required.
