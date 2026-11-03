# AGENTS.md

## Project type

This is the `ansible-playbooks-infra` playbook project, not an Ansible
collection. It owns inventory examples, shared variables, and playbooks that
compose sibling `ak1ra_lab` libraries; reusable roles and plugins live in
`../ansible-collection-general`.

## Skills

Actively use the `developing-ansible` skill for Ansible work; load it before
writing or reviewing playbooks, roles, plugins, inventory, Molecule, or
collection metadata.

Prefer a user-level installation of the skill. Agents that do not have it
installed may bootstrap from
`https://raw.githubusercontent.com/ak1ra-komj/agents-skills/refs/heads/master/skills/developing-ansible/SKILL.md`;
the URL is a fallback, not the normal workflow.

## Layout and collections

- Keep `playbooks/apt_install/`, `playbooks/apt_repository/`,
  `playbooks/go_build/`, `playbooks/github_releases/`, and the four top-level
  Debian/Docker profiles.
- New third-party repository recipes belong in `playbooks/apt_repository/`.
  They compose `ak1ra_lab.general.apt_repository` and keep package installation
  and `dpkg_selections: hold` as inline playbook tasks. Do not add shared task
  or vars YAML below `playbooks/`; `just syntax` treats every `*.yml` there as a
  playbook.
- The legacy `playbooks/apt_install/` tree remains for the published 0.4.0
  behavior. Keep it working; do not port new recipes into it.
- Keep relative imports working: `docker-defaults.yml` imports
  `debian-base-defaults.yml`, and `docker-vps.yml` imports `debian-base-vps.yml`.
- Keep `hosts: "{{ playbook_hosts | default('localhost') }}"` so every
  playbook can be redirected without editing it.
- Every play sets `name`, `hosts`, `become`, and any required facts; use FQCNs
  and do not silently change privilege or connection behavior.
- `collections/requirements.yml` pins `ak1ra_lab.general` to exactly `0.4.0`;
  do not loosen it. Galaxy resolves transitive deps, so do not duplicate them.
  The 0.4.0 release does not contain `apt_repository`; bump the pin only after
  the collection release that ships the role is published.
- `just collections-install-local` is only for the local sibling-checkout
  overlay; it installs the checkout with `--force` and resolves its `galaxy.yml`
  dependencies. `GENERAL_COLLECTION` overrides the path.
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
- `just sync` installs tooling. `just run <path>` adds the `playbooks/` prefix
  and `.yml` suffix, e.g. `just run apt_repository/grafana`.
- Before commit, run `just lint` (ansible-lint, production profile) and
  `just syntax`; install the pinned collections first if the tree is empty.
- `just syntax` must keep using `find playbooks -name '*.yml'`; do not replace
  it with a `playbooks/*.yml` glob that skips subdirectories.

## Workflow and safety

- Preserve migrated playbook behavior and the existing layout unless the task
  explicitly changes them; keep changes consistent with surrounding files.
- Do not add collection role logic, plugins, or shared test fixtures here;
  change the collection repository instead.
- No unpublished-dependency workarounds in CI, tests, docs, or release; the
  local overlay is for local co-development only.
- Do not commit real hostnames, addresses, SSH details, secrets, or vault data;
  `inventory/hosts.yml` is documentation-only and the secret paths are ignored.
- When a recipe exposes a bug in a collection role, fix it upstream and
  validate there; keep this repository's change to the composition.
