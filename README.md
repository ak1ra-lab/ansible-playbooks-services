# ak1ra-lab services playbooks

Orchestration layer for the network and certificate services run by the
`ak1ra_lab` Ansible collections. The collection repositories under
`../ansible-collection-*` are libraries: they own roles, modules, filters and
lookup plugins. This project owns the inventory examples, the group/host
variable contracts, the entry-point playbooks and the operator scripts.

It is one half of the playbook split. Infrastructure recipes (Debian, Docker,
apt, Go builds and release downloads) live in `ansible-playbooks-infra`; this
repository owns the network and certificate services.

## Layout

```text
ansible-playbooks-services/
  ansible.cfg
  collections/
    requirements.yml          # published collections, exact pins
  inventory/
    hosts.yml
    group_vars/
      all.yml
      mihomo_client.yml
      mihomo_server.yml
  playbooks/
    acme-dns.yml
    certbot.yml
    cloud_init.yml
    mihomo_client.yml
    mihomo_install.yml
    mihomo_server.yml
    mihomo_server_certbot.yml
    netplan_static.yml
    systemd_bridge.yml
    systemd_netns.yml
    systemd_resolved.yml
  scripts/
    acme-dns-register.sh
    acme-dns-register.env.example
    install_collections.sh
```

`collections/ansible_collections/` is generated and ignored. The requirement
files are the source of truth for collection versions. The repository reuses
the collection tooling conventions: `.editorconfig`, `.yamlfmt.yml`,
`.pre-commit-config.yaml`, `ansible.cfg` and the production `ansible-lint`
profile.

Ansible loads `group_vars` by exact group name. The example inventory and the
playbook defaults use underscore group names (`mihomo_server`,
`mihomo_client`), so `inventory/group_vars/*.yml` files match those names
directly; no symlinks are needed.

## Requirements

- `uv` for the Python controller environment.
- `just` as the command runner.
- Podman is not required by the shipped playbooks. It is only needed if you
  extend this project with a container-based service or run Molecule against a
  collection checkout.

The playbooks target systemd-based Linux hosts. The mihomo roles deploy a
static binary; the network playbooks assume normal root SSH access and
`become: true`.

## Controller setup

Install the controller tooling and the published collection set:

```shell
uv sync --locked --no-dev --group lint
just collections-install
```

`just collections-install` uses `collections/requirements.yml`, which pins
`ak1ra_lab.network` to `0.4.0` and `ak1ra_lab.certificate` to `0.1.0`.
Galaxy resolves `ak1ra_lab.general` and the third-party dependencies
(`ansible.posix`, `community.general`, `ansible.utils`, `kubernetes.core`)
from the collections' `galaxy.yml` files.

### Local collection development

While a sibling collection is unpublished or needs local changes, install the
local checkouts into the project collection tree:

```shell
just collections-install-local
```

The script installs these checkouts in dependency order with `--force`:

```text
../ansible-collection-general
../ansible-collection-certificate
../ansible-collection-network
```

Galaxy resolves each checkout's `galaxy.yml` dependencies and leaves already
installed collections in place. Order matters: general must be present before
certificate and network resolve it.

Override the paths when the checkouts live elsewhere:

```shell
GENERAL_COLLECTION=/path/to/general \
CERTIFICATE_COLLECTION=/path/to/certificate \
NETWORK_COLLECTION=/path/to/network \
just collections-install-local
```

Local mode is intentionally confined to this playbook project. It is not used
by CI, release workflows or the published `requirements.yml`. Run
`just collections-install` again to return to the released set.

## Playbooks

Run a playbook by its name under `playbooks/`, without the `.yml` suffix:

```shell
just run mihomo_server
just run certbot
just run mihomo_server_certbot
```

Every playbook accepts `playbook_hosts` to override its default inventory
group:

```shell
uv run ansible-playbook playbooks/mihomo_server.yml \
  -e playbook_hosts=mihomo_server
```

### Network

| Playbook | Default group | Purpose |
| --- | --- | --- |
| `cloud_init.yml` | `cloud_image_vms` | Manage cloud-init drop-ins under `/etc/cloud/cloud.cfg.d`, including network ownership and SSH host-key behavior. |
| `mihomo_client.yml` | `mihomo_client` | Deploy the mihomo TUN transparent-proxy client (binary, profile, providers, service). |
| `mihomo_install.yml` | `localhost` | Install or upgrade only the static mihomo binary. |
| `mihomo_server.yml` | `mihomo_server` | Deploy the mihomo proxy server with externally supplied TLS material. |
| `netplan_static.yml` | `cloud_image_vms` | Capture live IPv4 state into a static netplan file and apply it. This can change the host's network path; keep console access. |
| `systemd_bridge.yml` | `localhost` | Manage declarative host-level Linux bridges through systemd-networkd. |
| `systemd_netns.yml` | `localhost` | Build a network-namespace egress path on shared bridges. |
| `systemd_resolved.yml` | `cloud_image_vms` | Configure systemd-resolved as the host resolver (DNS, DoT, stub listener). |

`systemd_netns.yml` applies declared bridges first and flushes their
handlers before validating the namespace, so a fresh host can be brought up in
one run. Use distinct `systemd_netns_name` values when a host carries several
namespaces.

### Certificates

| Playbook | Default group | Purpose |
| --- | --- | --- |
| `acme-dns.yml` | `acme_dns` | Deploy the acme-dns server. |
| `certbot.yml` | `certbot` | Obtain and renew certificates with certbot (DNS-01 or HTTP-01). |

### Composition

| Playbook | Default group | Purpose |
| --- | --- | --- |
| `mihomo_server_certbot.yml` | `mihomo_server` | Run the certbot role, install the mihomo binary and deploy the server; the role copies the certbot lineage and installs the renewal hook. |

`mihomo_server.yml` and `mihomo_server_certbot.yml` are alternative
entry points for the same server role. Use the first when TLS material is
managed outside this project, and the second when certbot should issue the
lineage on the same host.

## Inventory and secrets

`inventory/hosts.yml` contains documentation-only RFC 5737 addresses. Replace
them with real hosts or pass a private inventory with `-i`. Keep the group
names the playbooks default to (`cloud_image_vms`, `mihomo_client`,
`mihomo_server`, `acme_dns`, `certbot`), or override `playbook_hosts`.

Hand-managed variables live in `inventory/group_vars/` and
`inventory/host_vars/`; Ansible loads them next to the configured inventory
file. `inventory/host_vars/`, `config/`, `credentials/`, `.env` and `*.env`
are ignored. Never commit plaintext secrets; keep credentials and subscription
URLs in Ansible Vault.

The mihomo server writes generated credentials to
`inventory/host_vars/<host>/mihomo_server.yml` (mode `0600`) and client nodes
to `config/client_outbounds/<host>.proxies.yaml` on the controller. The
`mihomo_server` group vars point both paths at the project tree so Ansible
auto-loads the credentials on later runs instead of regenerating them. The
mihomo client writes its Clash API secret to
`inventory/host_vars/<host>/mihomo_client.yml`.

Point the client at the generated server artifacts in
`inventory/group_vars/mihomo_client.yml`:

```yaml
mihomo_client_selfhost_files:
  - "{{ inventory_dir }}/../config/client_outbounds/node01.proxies.yaml"
```

### acme-dns registration

`scripts/acme-dns-register.sh` registers an acme-dns account and updates its
TXT record. Copy the example environment file and fill in the API URL:

```shell
cp scripts/acme-dns-register.env.example scripts/acme-dns-register.env
$EDITOR scripts/acme-dns-register.env
./scripts/acme-dns-register.sh              # register (if needed) and update
./scripts/acme-dns-register.sh "my-value"   # update with an explicit TXT
```

The script writes the generated account fields back to
`scripts/acme-dns-register.env`. That file is ignored; do not commit it or any
real credentials.

## Certificates and mihomo

`ak1ra_lab.network` does not depend on `ak1ra_lab.certificate`, and
`mihomo_server` never issues certificates. The composition lives here:

- `mihomo_server.yml` applies `mihomo_install` and
  `mihomo_server`. TLS is supplied externally: set
  `mihomo_server_tls_certificate_path` / `_key_path`, or configure
  `mihomo_server_tls_source_certificate_path` / `_key_path` so the role copies
  an operator-managed pair into a service-readable location.
- `mihomo_server_certbot.yml` applies exactly three roles:
  `ak1ra_lab.certificate.certbot`, `ak1ra_lab.network.mihomo_install` and
  `ak1ra_lab.network.mihomo_server`. It contains no path-resolution tasks and
  no local template.

The certbot composition derives the TLS source paths and the renewal hook from
`certbot_config_dir` (default `/etc/letsencrypt`) and
`mihomo_server_tls_certbot_lineage` (default `mihomo_server_hostname`) inside
`playbooks/mihomo_server_certbot.yml`. Manual-TLS playbooks use the same
`mihomo_server` group, so these paths are deliberately not defaults in
`inventory/group_vars/mihomo_server.yml`; the role's source pair and renewal
hook stay disabled unless the certbot composition (or an explicit host var)
turns them on.

Configure certbot in the inventory: `certbot_email`, `certbot_certificates`,
`certbot_challenge` and the provider credentials. The lineage must be present
in `certbot_certificates`; override `mihomo_server_tls_certbot_lineage` for a
wildcard or differently named certificate. The role copies the pair to
`/etc/mihomo/tls` and installs the deploy hook, so a renewal refreshes the
service-readable files and reloads mihomo.

For manual TLS, set a readable pair in host vars:

```yaml
mihomo_server_tls_certificate_path: /etc/ssl/private/node01/fullchain.pem
mihomo_server_tls_key_path: /etc/ssl/private/node01/privkey.pem
```

## Checks

```shell
just lint    # ansible-lint (production profile)
just syntax  # ansible-playbook --syntax-check over playbooks/*.yml
just all
```

CI installs the exact Galaxy pins, runs `ansible-lint`, and syntax-checks every
YAML playbook. Run the equivalent commands locally before committing.
