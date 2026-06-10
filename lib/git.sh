#!/usr/bin/env bash

initialize_git_repository() {
    if [ "$ENABLE_GIT" != "true" ]; then
        log_warn "Git 초기화를 건너뜁니다."
        return
    fi

    if [ -d ".git" ]; then
        log_info "Git repository가 이미 존재합니다."
        return
    fi

    log_info "Git repository를 초기화합니다."
    git init
}
