#!/usr/bin/env bash

initialize_python_environment() {
    log_info "uv Python ${PYTHON_VERSION} 설치/확인을 진행합니다."
    uv python install "$PYTHON_VERSION"

    log_info ".python-version을 생성합니다."
    uv python pin "$PYTHON_VERSION"

    if [ -d ".venv" ]; then
        log_info ".venv가 이미 존재합니다. 생성은 건너뜁니다."
        return
    fi

    log_info "uv로 .venv 가상환경을 생성합니다."
    uv venv --python "$PYTHON_VERSION" .venv
}

sync_development_environment() {
    log_info "uv dev 환경을 동기화합니다."
    uv sync
}
