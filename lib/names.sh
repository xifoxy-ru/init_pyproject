#!/usr/bin/env bash

PROJECT_NAME=""
DISTRIBUTION_NAME=""
PACKAGE_NAME=""
CLI_NAME=""
PACKAGE_DIR=""
PACKAGE_PATH=""
SOURCE_ROOT=""
TYPE_TARGETS=""
COVERAGE_SOURCE=""
PY_TARGET=""

normalize_distribution_name() {
    local raw_name="$1"

    echo "$raw_name" \
        | tr '[:upper:]' '[:lower:]' \
        | sed -E 's/[^a-z0-9._-]+/-/g' \
        | sed -E 's/[-_.]+/-/g' \
        | sed -E 's/^-+//; s/-+$//'
}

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
    DISTRIBUTION_NAME="$(normalize_distribution_name "$PROJECT_NAME")"
    PACKAGE_NAME="$(normalize_package_name "$PROJECT_NAME")"
    CLI_NAME="$DISTRIBUTION_NAME"
    PY_TARGET="py${PYTHON_VERSION/./}"

    [ -n "$DISTRIBUTION_NAME" ] || fail "배포 이름을 만들 수 없습니다. 프로젝트 이름을 영문/숫자 조합으로 지정하세요."
    [ -n "$PACKAGE_NAME" ] || fail "패키지 이름을 만들 수 없습니다. 프로젝트 이름을 영문/숫자 조합으로 지정하세요."

    case "$LAYOUT" in
        src)
            PACKAGE_DIR="src/${PACKAGE_NAME}"
            PACKAGE_PATH="src/${PACKAGE_NAME}"
            SOURCE_ROOT="src"
            TYPE_TARGETS="src main.py"
            COVERAGE_SOURCE="src"
            ;;
        flat)
            PACKAGE_DIR="${PACKAGE_NAME}"
            PACKAGE_PATH="${PACKAGE_NAME}"
            SOURCE_ROOT="."
            TYPE_TARGETS="${PACKAGE_NAME} main.py"
            COVERAGE_SOURCE="${PACKAGE_NAME}"
            ;;
        *)
            fail "지원하지 않는 layout입니다: ${LAYOUT}"
            ;;
    esac

    if [ "$PROFILE" != "basic" ]; then
        TYPE_TARGETS="${TYPE_TARGETS} scripts"
    fi
}

print_plan() {
    cat <<PLAN
Project initialization plan
---------------------------
Python target version : ${PYTHON_VERSION}
Tool target           : ${PY_TARGET}
Project directory     : ${PROJECT_DIR}
Project name          : ${PROJECT_NAME}
Distribution name     : ${DISTRIBUTION_NAME}
Package name          : ${PACKAGE_NAME}
CLI name              : ${CLI_NAME}
Layout                : ${LAYOUT}
Package directory     : ${PACKAGE_DIR}
Profile               : ${PROFILE}
Git                   : ${ENABLE_GIT}
VSCode                : ${ENABLE_VSCODE}
Pre-commit            : ${ENABLE_PRE_COMMIT}
Initial checks        : ${RUN_CHECKS}
Environment manager   : uv
Build backend         : hatchling
PLAN
    echo ""
}
