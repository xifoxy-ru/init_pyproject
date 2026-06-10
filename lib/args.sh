#!/usr/bin/env bash

PYTHON_VERSION=""
PROJECT_DIR=""
PROFILE="full"
ENABLE_GIT="true"
ENABLE_VSCODE="true"
ENABLE_PRE_COMMIT="true"
RUN_CHECKS="true"

show_usage() {
    cat <<'USAGE'
Usage:
  init_pyproject.sh <python-version> <project-dir> [options]

Examples:
  init_pyproject.sh 3.11 ./my_project
  init_pyproject.sh 3.12 ./prefix-suffix --profile full
  init_pyproject.sh 3.11 ./practice_cli --profile cli --no-pre-commit

Options:
  --profile <basic|cli|full>  Project profile. Default: full
  --no-git                    Do not run git init
  --no-vscode                 Do not create .vscode files
  --no-pre-commit             Do not create/install pre-commit hooks
  --no-checks                 Skip initial black/isort/pytest checks
  -h, --help                  Show this help message
USAGE
}

parse_args() {
    if [ "$#" -lt 1 ]; then
        show_usage
        exit 1
    fi

    while [ "$#" -gt 0 ]; do
        case "$1" in
            -h|--help)
                show_usage
                exit 0
                ;;
            --profile)
                [ "$#" -ge 2 ] || fail "--profile 옵션에는 값이 필요합니다."
                PROFILE="$2"
                shift 2
                ;;
            --no-git)
                ENABLE_GIT="false"
                shift
                ;;
            --no-vscode)
                ENABLE_VSCODE="false"
                shift
                ;;
            --no-pre-commit)
                ENABLE_PRE_COMMIT="false"
                shift
                ;;
            --no-checks)
                RUN_CHECKS="false"
                shift
                ;;
            --*)
                fail "알 수 없는 옵션입니다: $1"
                ;;
            *)
                if [ -z "$PYTHON_VERSION" ]; then
                    PYTHON_VERSION="$1"
                elif [ -z "$PROJECT_DIR" ]; then
                    PROJECT_DIR="$1"
                else
                    fail "알 수 없는 인자입니다: $1"
                fi
                shift
                ;;
        esac
    done

    [ -n "$PYTHON_VERSION" ] || fail "Python 버전을 입력하세요. 예: 3.11"
    [ -n "$PROJECT_DIR" ] || fail "프로젝트 폴더를 입력하세요. 예: ./my_project"

    if [[ ! "$PYTHON_VERSION" =~ ^3\.[0-9]+$ ]]; then
        fail "Python version 형식이 올바르지 않습니다: ${PYTHON_VERSION}. 예: 3.10, 3.11, 3.12"
    fi

    case "$PROFILE" in
        basic|cli|full) ;;
        *) fail "지원하지 않는 profile입니다: ${PROFILE}. 사용 가능: basic, cli, full" ;;
    esac

    if [ "$PROFILE" = "basic" ]; then
        ENABLE_PRE_COMMIT="false"
    fi
}
