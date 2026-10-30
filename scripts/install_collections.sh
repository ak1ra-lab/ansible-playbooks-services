#!/usr/bin/env bash

# Install the collections used by this playbook project.
#
#   galaxy  Install the exact pinned set from collections/requirements.yml.
#           Galaxy resolves the transitive dependencies declared in each
#           collection's galaxy.yml.
#
#   local   Install the third-party dependencies from
#           collections/requirements-deps.yml, then install the sibling
#           ak1ra_lab.general checkout with --no-deps.
#
# The local mode exists only for local co-development. It is explicitly not
# used by CI or release workflows.

set -o errexit -o nounset -o pipefail

project_root="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
collections_dir="${project_root}/collections"
galaxy_bin="${ANSIBLE_GALAXY:-ansible-galaxy}"
mode="${1:?Usage: $0 <galaxy|local>}"

case "${mode}" in
    galaxy)
        "${galaxy_bin}" collection install \
            --force \
            --requirements-file "${collections_dir}/requirements.yml" \
            --collections-path "${collections_dir}"
        ;;
    local)
        general="${GENERAL_COLLECTION:-${project_root}/../ansible-collection-general}"

        if [[ ! -d "${general}" ]]; then
            echo "Local collection not found: ${general}" >&2
            exit 1
        fi

        # --no-deps below means these must be installed explicitly first.
        "${galaxy_bin}" collection install \
            --force \
            --requirements-file "${collections_dir}/requirements-deps.yml" \
            --collections-path "${collections_dir}"

        "${galaxy_bin}" collection install \
            --force \
            --no-deps \
            --collections-path "${collections_dir}" \
            "${general}"
        ;;
    *)
        echo "Usage: $0 <galaxy|local>" >&2
        exit 2
        ;;
esac
