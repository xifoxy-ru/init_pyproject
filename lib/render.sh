#!/usr/bin/env bash

render_template() {
    local template_path="$1"
    local output_path="$2"

    mkdir -p "$(dirname "$output_path")"

    sed \
        -e "s|__PROJECT_NAME__|${PROJECT_NAME}|g" \
        -e "s|__PACKAGE_NAME__|${PACKAGE_NAME}|g" \
        -e "s|__PYTHON_VERSION__|${PYTHON_VERSION}|g" \
        -e "s|__PY_TARGET__|${PY_TARGET}|g" \
        -e "s|__PROFILE__|${PROFILE}|g" \
        "$template_path" > "$output_path"
}

copy_template() {
    local template_path="$1"
    local output_path="$2"

    mkdir -p "$(dirname "$output_path")"
    cp "$template_path" "$output_path"
}
