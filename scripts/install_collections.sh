#!/usr/bin/env bash

# Install the collections used by this playbook project.
#
#   galaxy  Install the exact pinned set from collections/requirements.yml.
#           Galaxy resolves the transitive dependencies declared in each
#           collection's galaxy.yml.
#
#   local   Install the sibling ak1ra_lab.general checkout. Its galaxy.yml
#           dependencies are resolved from Galaxy, while already installed
#           collections are left in place. Local mode is only for local
#           co-development and is never used by CI or release workflows.

set -o errexit -o nounset

project_root="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
collections_dir="${project_root}/collections"
galaxy_bin="${ANSIBLE_GALAXY:-ansible-galaxy}"
mode="${1:?Usage: $0 <galaxy|local>}"

case "${mode}" in
    galaxy)
        "${galaxy_bin}" collection install \
            --requirements-file "${collections_dir}/requirements.yml" \
            --collections-path "${collections_dir}"
        ;;
    local)
        general="${GENERAL_COLLECTION:-${project_root}/../ansible-collection-general}"

        if [[ ! -d "${general}" ]]; then
            echo "Local collection not found: ${general}" >&2
            exit 1
        fi

        # --force rebuilds the local checkout; its already-installed Galaxy
        # dependencies are left in place.
        "${galaxy_bin}" collection install \
            --force \
            --collections-path "${collections_dir}" \
            "${general}"
        ;;
    *)
        echo "Usage: $0 <galaxy|local>" >&2
        exit 2
        ;;
esac
