# AGENTS.md

## Project type

This is the `ansible-playbooks-services` playbook project, not an Ansible
collection. It owns inventory examples, variables, and network/certificate
playbooks composing sibling `ak1ra_lab` libraries; roles live in collections.

## Skills

Actively use the `developing-ansible` skill for Ansible work; load it before
writing or reviewing playbooks, roles, plugins, inventory, Molecule, or
collection metadata.

Prefer a user-level installation of the skill. Agents that do not have it
installed may bootstrap from
`https://raw.githubusercontent.com/ak1ra-komj/agents-skills/refs/heads/master/skills/developing-ansible/SKILL.md`;
the URL is a fallback, not the normal workflow.

## Layout and collections

- Keep the flat layout: every entry point lives directly under `playbooks/`,
  including `mihomo_server_certbot.yml`.
- Keep `hosts: "{{ playbook_hosts | default('<group>') }}"` and the underscore
  groups `mihomo_client`, `mihomo_server`, `cloud_image_vms`, `acme_dns`,
  `certbot`, and `localhost`.
- Keep `mihomo_server.yml` manual-TLS only: `mihomo_install` then `mihomo_server`.
- Keep `mihomo_server_certbot.yml` a thin composition of exactly certbot,
  `mihomo_install`, and `mihomo_server`; do not add a local role or hook.
- Use FQCNs. Every play sets `name`, `hosts`, and `become`, with facts declared
  when needed; do not silently change privilege or connection behavior.
- `collections/requirements.yml` pins `ak1ra_lab.network` to exactly `0.4.0`
  and `ak1ra_lab.certificate` to exactly `0.1.0`; do not loosen or duplicate deps.
- `just collections-install-local` is only for the local sibling-checkout
  overlay; it installs the checkouts in dependency order with `--force` and
  resolves their `galaxy.yml` dependencies. `GENERAL_COLLECTION`,
  `CERTIFICATE_COLLECTION`, and `NETWORK_COLLECTION` override the paths.
- The local overlay must never appear in CI, release workflows, tests, docs, or
  the published requirements; use `just collections-install` otherwise.
- `collections/ansible_collections/` is generated and ignored.

## YAML and documentation

Use `.yml` for Ansible and repository YAML files. Unavoidable exceptions:

- `galaxy.yml` already uses `.yml`.
- `changelogs/config.yaml` is hardcoded by antsibull-changelog.
- `.pre-commit-config.yaml` stays `.yaml` because pre-commit 4.7 discovers only
  that name.
- Generated or upstream filenames such as `*.proxies.yaml`, `host_vars/*.yaml`,
  `50-cloud-init.yaml`, netplan files, and downloaded manifests keep their names.

Collection role contracts live in `roles/<role>/meta/argument_specs.yml` inside
each collection; generated role docs come from those specs. Role READMEs are
concise narrative and must not duplicate variable tables; link the reference.

## Tooling and validation

- Use **uv** and **just**; never `pip` or `poetry`. Run Ansible through
  `uv run` so the project-local ansible-core is used.
- `just sync` installs tooling. `just run mihomo_server` adds the `playbooks/`
  prefix and `.yml` suffix; `just run mihomo_server_certbot` uses the composition.
- Before commit, run `just lint` (ansible-lint, production profile) and
  `just syntax`; install the pinned collections first if the tree is empty.
- `just syntax` must keep using `find playbooks -name '*.yml'`; do not replace
  it with a glob that skips nested files.

## Workflow and safety

- Preserve migrated playbook behavior and the flat layout unless the task changes them.
- `ak1ra_lab.network` stays independent of `ak1ra_lab.certificate`; this certbot
  composition derives TLS paths and the renewal hook from `certbot_config_dir`
  and `mihomo_server_tls_certbot_lineage` as play vars.
- Do not add certbot switches to the network collection; use its generic
  `mihomo_server_tls_renewal_hook_enabled` and `_path`.
- No unpublished-dependency workarounds in CI, tests, docs, or release; the
  local overlay is for local co-development only.
- Do not commit real hostnames, addresses, SSH details, secrets, or vault data;
  generated mihomo credentials and `config/` artifacts stay ignored.
- When a playbook exposes a bug in a collection role, fix it upstream and
  validate there; keep this repository's change to the composition.
