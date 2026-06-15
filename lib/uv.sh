#!/usr/bin/env bash

initialize_python_environment() {
    log_info "uv Python ${PYTHON_VERSION} 사용 가능 여부를 확인합니다."

    if uv python find "$PYTHON_VERSION" >/dev/null 2>&1; then
        log_info "사용 가능한 Python ${PYTHON_VERSION}을 찾았습니다."
    else
        log_info "Python ${PYTHON_VERSION}을 찾지 못해 uv로 설치합니다."
        uv python install "$PYTHON_VERSION"
    fi

    log_info ".python-version을 생성합니다."
    uv python pin "$PYTHON_VERSION"

    if [ -d ".venv" ]; then
        log_info ".venv가 이미 존재합니다. 생성은 건너뜁니다."
        return
    fi

    log_info "uv로 .venv 가상환경을 생성합니다."
    uv venv --python "$PYTHON_VERSION" --prompt "$PROJECT_NAME" .venv
}

sync_development_environment() {
    log_info "uv dev 환경을 동기화합니다."
    uv sync
}
