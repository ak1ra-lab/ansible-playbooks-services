# AGENTS.md

## Project type

This is the `ansible-playbooks-services` playbook project, not an Ansible
collection. Reusable roles, modules, filters, and lookup plugins live in the
sibling `ak1ra_lab` collection repositories; this repository owns playbooks,
recipes, inventory policy, and operator scripts.

## Skills

Actively use the `developing-ansible` skill for Ansible work; load it before
writing or reviewing playbooks, roles, plugins, inventory, Molecule, or
collection metadata.

Prefer a user-level installation of the skill. Agents that do not have it
installed may bootstrap from
`https://raw.githubusercontent.com/ak1ra-komj/agents-skills/refs/heads/master/skills/developing-ansible/SKILL.md`;
the URL is a fallback, not the normal workflow.

## Rules

- Do not add reusable role/plugin logic or local roles here; change the
  collection repository and keep this repository to composition.
- Keep `collections/requirements.yml` exact. `ak1ra_lab.general` stays at
  `0.4.0` until 0.5.0 ships `apt_repository`; use
  `just collections-install-local` for the apt recipes until then. The local
  overlay is never used by CI or release workflows.
- Run playbooks directly with `ansible-playbook playbooks/<path>.yml` from the
  repository root; the project `ansible.cfg` supplies the collections and
  inventory paths. Use `uv run ansible-playbook` when the pinned ansible-core
  matters.
- Every play sets `name`, `hosts`, and `become`; use FQCNs and keep
  `playbook_hosts` overridable. Do not add shared task or vars YAML under
  `playbooks/`: every `*.yml` there is a playbook.
- Keep inventory private. `inventory/hosts.example.yml` is the only tracked
  inventory file; everything else under `inventory/` is ignored. Add real
  hosts and `group_vars/` locally, or use `~/.ansible/inventory`. Never commit
  hostnames, addresses, SSH details, secrets, or vault data.
- Use `.yml` for repository YAML; keep the existing `.yaml` exceptions
  (`.pre-commit-config.yaml`, antsibull-changelog `config.yaml`, upstream
  filenames).
- Before commit, run `just lint` and `just syntax`. `just syntax` must keep
  using `find playbooks -name '*.yml'`.
- When a playbook exposes a collection bug, fix it upstream and keep the local
  change to the composition.
