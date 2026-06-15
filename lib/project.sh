#!/usr/bin/env bash

initialize_project_directory() {
    mkdir -p "$PROJECT_DIR"
    cd "$PROJECT_DIR"
}

render_project_files() {
    local template_root="${SCRIPT_DIR}/templates"

    log_info "프로젝트 디렉토리 구조를 생성합니다."
    mkdir -p "$PACKAGE_DIR" tests scripts
    touch "${PACKAGE_DIR}/__init__.py"

    render_template "${template_root}/project/app.py.tpl" "${PACKAGE_DIR}/app.py"
    render_template "${template_root}/project/cli.py.tpl" "${PACKAGE_DIR}/cli.py"
    render_template "${template_root}/project/__main__.py.tpl" "${PACKAGE_DIR}/__main__.py"
    render_template "${template_root}/project/main.py.tpl" "main.py"
    render_template "${template_root}/project/test_app.py.tpl" "tests/test_app.py"
    render_template "${template_root}/project/pyproject.toml.tpl" "pyproject.toml"
    render_template "${template_root}/project/Makefile.tpl" "Makefile"
    render_template "${template_root}/project/README.md.tpl" "README.md"
    copy_template "${template_root}/project/env.example.tpl" ".env.example"

    if [ "$PROFILE" != "basic" ]; then
        copy_template "${template_root}/project/input.txt.tpl" "input.txt"
        copy_template "${template_root}/scripts/debug_stdin.py.tpl" "scripts/debug_stdin.py"
    fi

    if [ "$ENABLE_PRE_COMMIT" = "true" ]; then
        copy_template "${template_root}/project/pre-commit-config.yaml.tpl" ".pre-commit-config.yaml"
        copy_template "${template_root}/scripts/update_hooks.py.tpl" "scripts/update_hooks.py"
        copy_template "${template_root}/scripts/update_hooks.sh.tpl" "scripts/update_hooks.sh"
        chmod +x "scripts/update_hooks.sh"
    fi

    if [ "$ENABLE_VSCODE" = "true" ]; then
        render_template "${template_root}/vscode/settings.json.tpl" ".vscode/settings.json"
        copy_template "${template_root}/vscode/launch.json.tpl" ".vscode/launch.json"
        copy_template "${template_root}/vscode/tasks.json.tpl" ".vscode/tasks.json"
        copy_template "${template_root}/vscode/extensions.json.tpl" ".vscode/extensions.json"
    fi
}

install_pre_commit_hook() {
    if [ "$ENABLE_PRE_COMMIT" != "true" ]; then
        log_warn "pre-commit 설정을 건너뜁니다."
        return
    fi

    log_info "pre-commit Git hook을 설치합니다."
    uv run pre-commit install
}

run_initial_checks() {
    if [ "$RUN_CHECKS" != "true" ]; then
        log_warn "초기 검사를 건너뜁니다."
        return
    fi

    log_info "초기 smoke test를 실행합니다."
    uv run python -c "import ${PACKAGE_NAME}; print(${PACKAGE_NAME}.__name__)"
    uv run python main.py
    uv run python -m "${PACKAGE_NAME}"
    uv run "${CLI_NAME}"

    log_info "초기 포맷/품질 검사를 실행합니다."
    uv run black .
    uv run isort .
    uv run black --check .
    uv run isort --check-only .
    uv run ruff check .
    uv run mypy ${TYPE_TARGETS}
    uv run pytest
}

print_next_steps() {
    log_success "프로젝트 초기화 완료."
    cat <<NEXT

Next steps
----------
cd ${PROJECT_DIR}
code .

Common commands
---------------
make sync
make sync-prod
make run
make run-module
make run-cli
make run-input
make test
make format
make lint
make type
make coverage
make check
make build
make update-hooks

Direct commands
---------------
uv run python main.py
uv run python -m ${PACKAGE_NAME}
uv run ${CLI_NAME}
NEXT
}
