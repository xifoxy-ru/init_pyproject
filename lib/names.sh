#!/usr/bin/env bash

PROJECT_NAME=""
PACKAGE_NAME=""
PY_TARGET=""

normalize_package_name() {
    local raw_name="$1"

    echo "$raw_name" \
        | tr '[:upper:]' '[:lower:]' \
        | sed -E 's/[^a-z0-9]+/_/g' \
        | sed -E 's/^_+//; s/_+$//'
}

derive_project_names() {
    PROJECT_DIR="${PROJECT_DIR%/}"
    PROJECT_NAME="$(basename "$PROJECT_DIR")"
    PACKAGE_NAME="$(normalize_package_name "$PROJECT_NAME")"
    PY_TARGET="py${PYTHON_VERSION/./}"

    [ -n "$PACKAGE_NAME" ] || fail "패키지 이름을 만들 수 없습니다. 프로젝트 이름을 영문/숫자 조합으로 지정하세요."
}

print_plan() {
    cat <<PLAN
Project initialization plan
---------------------------
Python target version : ${PYTHON_VERSION}
Tool target           : ${PY_TARGET}
Project directory     : ${PROJECT_DIR}
Project name          : ${PROJECT_NAME}
Package name          : ${PACKAGE_NAME}
Profile               : ${PROFILE}
Git                   : ${ENABLE_GIT}
VSCode                : ${ENABLE_VSCODE}
Pre-commit            : ${ENABLE_PRE_COMMIT}
Initial checks        : ${RUN_CHECKS}
Environment manager   : uv
PLAN
    echo ""
}
