# Contributing

Contributions to the services playbooks are welcome. Read
[AGENTS.md](AGENTS.md) for the repository rules and the
[Code of Conduct](CODE_OF_CONDUCT.md) before opening an issue or pull request.

This repository is a playbook project. Reusable role, module, filter, and
lookup behavior belongs in the corresponding `ak1ra_lab` collection, not here.
The network and certificate collections are libraries; this project composes
them.

## Local setup

Requirements:

- `uv`
- `just`
- `bash`, `curl`, and `jq` for `scripts/acme-dns-register.sh` (optional)
- Podman only if you add a container-based service or run collection Molecule
  scenarios; the shipped playbooks do not need it

Create the controller environment and install the pinned collections:

```shell
uv sync --locked --no-dev --group lint
just collections-install
```

For local collection co-development, install the sibling checkouts instead:

```shell
just collections-install-local
# or
GENERAL_COLLECTION=/path/to/ansible-collection-general \
CERTIFICATE_COLLECTION=/path/to/ansible-collection-certificate \
NETWORK_COLLECTION=/path/to/ansible-collection-network \
just collections-install-local
```

Local mode is only for development. It installs the local checkouts in
dependency order with `--force`; Galaxy resolves the dependencies declared in
their `galaxy.yml` files. Do not use it in CI, release workflows, or committed
requirements.

## Running a playbook

Pass the name under `playbooks/` without `.yml`:

```shell
just run mihomo_server
just run mihomo_client
just run certbot
just run mihomo_server_certbot
```

Use `playbook_hosts` to target an inventory group or host:

```shell
just run mihomo_server -e playbook_hosts=mihomo_server
```

Most playbooks use `become: true` and modify the host network or service
state. Read the playbook header and keep console access for the netplan and
network-namespace recipes.

## Certbot and mihomo

`playbooks/mihomo_server.yml` is the manual-TLS wrapper: it applies
the installer and the server role only. `playbooks/mihomo_server_certbot.yml`
is the thin certbot composition with exactly three roles. The TLS source paths
and renewal hook live in `inventory/group_vars/mihomo_server.yml`, not in the
playbooks.

If the composition needs new behavior, prefer adding a documented variable or
role feature in the collection repositories. Do not add a local role or a
project-local renewal-hook template.

## Checks

Run the local checks before committing:

```shell
just lint
just syntax
just all
```

`just lint` runs `ansible-lint` with the production profile. `just syntax`
recurses over every YAML playbook under `playbooks/`. CI installs
`collections/requirements.yml` from Galaxy and runs the equivalent commands.

For a documentation-only change, `just lint` and `just syntax` are still cheap
and catch YAML or inventory mistakes. If you touch a script, run its own
`bash -n` check as well.

## Adding or changing a playbook

- Keep the existing path and name unless a rename is unavoidable.
- Compose existing collection roles rather than copying their tasks.
- Use FQCNs and keep `playbook_hosts` overridable with the underscore group
  name.
- Keep generated credentials, client artifacts, and secrets out of the
  repository.
- If a playbook needs new role behavior, open the change in the collection
  repository first.
- Keep `playbooks/mihomo_server.yml` free of certbot orchestration; the
  certbot composition is a separate entry point.

## Commits and pull requests

Keep commits focused and explain behavior changes in the body. Do not include
generated collections, local inventories, credentials, `.env` files, or editor
state. A pull request should state which playbooks were run or at least
syntax-checked and whether a collection change is required.
