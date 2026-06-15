#!/usr/bin/env bash

PYTHON_VERSION=""
PROJECT_DIR=""
PROFILE="full"
LAYOUT="src"
ENABLE_GIT="true"
ENABLE_VSCODE="true"
ENABLE_PRE_COMMIT="true"
RUN_CHECKS="true"
INTERACTIVE="false"

show_usage() {
    cat <<'USAGE'
Usage:
  init_pyproject.sh <python-version> <project-dir> [options]

Examples:
  init_pyproject.sh 3.11 ./my_project
  init_pyproject.sh 3.12 ./prefix-suffix --profile full
  init_pyproject.sh 3.11 ./practice_cli --profile cli --layout flat
  init_pyproject.sh 3.11 ./quick_script --profile basic --no-pre-commit
  init_pyproject.sh --interactive

Options:
  --profile <basic|cli|full>  Project profile. Default: full
  --layout <src|flat>         Python package layout. Default: src
                               src  = src/<package_name>/ package layout
                               flat = <package_name>/ package layout without src
  --no-git                    Do not run git init
  --no-vscode                 Do not create .vscode files
  --no-pre-commit             Do not create/install pre-commit hooks
  --no-checks                 Skip initial smoke/quality checks
  -i, --interactive            Choose options with a keyboard menu
  -h, --help                  Show this help message
USAGE
}


choose_menu() {
    local title="$1"
    shift
    local options=("$@")
    local index=0
    local key=""

    if [ ! -t 0 ]; then
        fail "대화형 메뉴는 터미널에서만 사용할 수 있습니다."
    fi

    while true; do
        printf "\033[?25l"
        printf "\n%s\n" "$title"

        local i
        for i in "${!options[@]}"; do
            if [ "$i" -eq "$index" ]; then
                printf "  > %s\n" "${options[$i]}"
            else
                printf "    %s\n" "${options[$i]}"
            fi
        done
        printf "\n방향키로 이동하고 Enter로 선택하세요.\n"

        IFS= read -rsn1 key
        if [[ "$key" == $'\x1b' ]]; then
            IFS= read -rsn2 key
            case "$key" in
                '[A') index=$(( (index - 1 + ${#options[@]}) % ${#options[@]} )) ;;
                '[B') index=$(( (index + 1) % ${#options[@]} )) ;;
            esac
        elif [[ "$key" == "" ]]; then
            printf "\033[?25h"
            printf "\n"
            MENU_RESULT="${options[$index]}"
            return 0
        fi

        printf "\033[%sA" "$(( ${#options[@]} + 4 ))"
        printf "\033[J"
    done
}

ask_text() {
    local prompt="$1"
    local default_value="${2:-}"
    local value=""

    if [ -n "$default_value" ]; then
        read -r -p "$prompt [$default_value]: " value
        printf "%s" "${value:-$default_value}"
    else
        read -r -p "$prompt: " value
        printf "%s" "$value"
    fi
}

collect_interactive_args() {
    PROJECT_DIR="$(ask_text "프로젝트 폴더" "./my_project")"
    PYTHON_VERSION="$(ask_text "Python 버전" "3.11")"

    choose_menu "Profile 선택" "full" "cli" "basic"
    PROFILE="$MENU_RESULT"

    choose_menu "Layout 선택" "src" "flat"
    LAYOUT="$MENU_RESULT"

    choose_menu "Git 초기화" "yes" "no"
    [ "$MENU_RESULT" = "yes" ] && ENABLE_GIT="true" || ENABLE_GIT="false"

    choose_menu "VSCode 설정 생성" "yes" "no"
    [ "$MENU_RESULT" = "yes" ] && ENABLE_VSCODE="true" || ENABLE_VSCODE="false"

    choose_menu "초기 검사 실행" "yes" "no"
    [ "$MENU_RESULT" = "yes" ] && RUN_CHECKS="true" || RUN_CHECKS="false"

    if [ "$PROFILE" = "basic" ]; then
        ENABLE_PRE_COMMIT="false"
    elif [ "$ENABLE_GIT" = "true" ]; then
        choose_menu "pre-commit hook 설치" "yes" "no"
        [ "$MENU_RESULT" = "yes" ] && ENABLE_PRE_COMMIT="true" || ENABLE_PRE_COMMIT="false"
    else
        ENABLE_PRE_COMMIT="false"
    fi
}

parse_args() {
    if [ "$#" -eq 0 ]; then
        INTERACTIVE="true"
        collect_interactive_args
    fi

    while [ "$#" -gt 0 ]; do
        case "$1" in
            -h|--help)
                show_usage
                exit 0
                ;;
            -i|--interactive)
                INTERACTIVE="true"
                shift
                collect_interactive_args
                ;;
            --profile)
                [ "$#" -ge 2 ] || fail "--profile 옵션에는 값이 필요합니다."
                PROFILE="$2"
                shift 2
                ;;
            --layout)
                [ "$#" -ge 2 ] || fail "--layout 옵션에는 값이 필요합니다."
                LAYOUT="$2"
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

    case "$LAYOUT" in
        src|flat) ;;
        *) fail "지원하지 않는 layout입니다: ${LAYOUT}. 사용 가능: src, flat" ;;
    esac

    if [ "$PROFILE" = "basic" ]; then
        ENABLE_PRE_COMMIT="false"
    fi

    if [ "$ENABLE_GIT" != "true" ] && [ "$ENABLE_PRE_COMMIT" = "true" ]; then
        log_warn "--no-git 사용으로 pre-commit hook 설치도 비활성화합니다."
        ENABLE_PRE_COMMIT="false"
    fi
}
