#!/usr/bin/env bash

require_command() {
    local command_name="$1"

    if ! command -v "$command_name" >/dev/null 2>&1; then
        case "$command_name" in
            uv)
                fail "uv 명령어를 찾을 수 없습니다. 설치: curl -LsSf https://astral.sh/uv/install.sh | sh"
                ;;
            git)
                fail "git 명령어를 찾을 수 없습니다. Git 설치 후 다시 실행하세요."
                ;;
            *)
                fail "필수 명령어를 찾을 수 없습니다: ${command_name}"
                ;;
        esac
    fi
}
