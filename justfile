# Show available recipes
default:
    @just --list --unsorted

# Sync the controller tooling
sync *ARGS:
    uv sync {{ARGS}} --group lint

# Install the exact pinned collections from Galaxy
collections-install:
    uv run bash scripts/install_collections.sh galaxy

# Install the sibling collection checkouts for local co-development.
# This is intentionally not used by CI or release workflows.
collections-install-local:
    uv run bash scripts/install_collections.sh local

# Remove the installed collection tree
collections-clean:
    rm -rf collections/ansible_collections

# Syntax-check every playbook
syntax:
    uv run ansible-playbook --syntax-check $(find playbooks -name '*.yml' | sort)

# Lint every playbook
lint:
    @test -d collections/ansible_collections || { echo "Run 'just collections-install' or 'just collections-install-local' first." >&2; exit 1; }
    uv run ansible-lint

# Run one playbook by name without the .yml suffix,
# e.g. `just run mihomo_server` or `just run mihomo_server_certbot`
run playbook *ARGS:
    uv run ansible-playbook playbooks/{{playbook}}.yml {{ARGS}}

# Run the local checks
all: lint syntax
