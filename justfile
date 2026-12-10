# Show available recipes
default:
    @just --list --unsorted

# Sync the controller tooling
sync *ARGS:
    uv sync {{ARGS}} --group lint

# Install the exact pinned collections from Galaxy
collections-install:
    uv run bash scripts/collections-install.sh galaxy

# Install the sibling collection checkouts for local co-development.
# This is intentionally not used by CI or release workflows.
collections-install-local:
    uv run bash scripts/collections-install.sh local

# Remove the installed collection tree
collections-clean:
    rm -rf collections/ansible_collections

# Syntax-check every playbook, including nested recipe directories
syntax:
    uv run ansible-playbook --syntax-check $(find playbooks -name '*.yml' | sort)

# Lint every playbook
lint:
    @test -d collections/ansible_collections || { echo "Run 'just collections-install' or 'just collections-install-local' first." >&2; exit 1; }
    uv run ansible-lint

# Scan master and dev git history for leaked secrets with trufflehog
# (skips private inventory branches such as group_vars/*)
secret-scan *ARGS:
    @command -v trufflehog >/dev/null 2>&1 || { echo "trufflehog not found in PATH" >&2; exit 1; }
    status=0; scanned=0; \
    for branch in master dev; do \
        if git show-ref --verify --quiet "refs/heads/$branch"; then \
            scanned=$((scanned + 1)); \
            echo "==> Scanning branch: $branch"; \
            trufflehog git --no-update --no-verification --fail --branch="$branch" {{ARGS}} file://. || status=$?; \
        fi; \
    done; \
    if [ "$scanned" -eq 0 ]; then echo "Neither master nor dev branch exists" >&2; exit 1; fi; \
    exit "$status"

# Run the local checks
all: lint syntax
