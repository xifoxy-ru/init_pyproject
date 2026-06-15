#!/usr/bin/env bash

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

source "${SCRIPT_DIR}/lib/log.sh"
source "${SCRIPT_DIR}/lib/args.sh"
source "${SCRIPT_DIR}/lib/names.sh"
source "${SCRIPT_DIR}/lib/checks.sh"
source "${SCRIPT_DIR}/lib/render.sh"
source "${SCRIPT_DIR}/lib/git.sh"
source "${SCRIPT_DIR}/lib/uv.sh"
source "${SCRIPT_DIR}/lib/project.sh"

main() {
    parse_args "$@"
    derive_project_names
    print_plan

    require_command "uv"

    if [ "$ENABLE_GIT" = "true" ] || [ "$ENABLE_PRE_COMMIT" = "true" ]; then
        require_command "git"
    fi

    initialize_project_directory
    render_project_files
    initialize_git_repository
    initialize_python_environment
    sync_development_environment
    install_pre_commit_hook
    run_initial_checks
    print_next_steps
}

main "$@"
