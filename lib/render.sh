#!/usr/bin/env bash

render_template() {
    local template_path="$1"
    local output_path="$2"

    mkdir -p "$(dirname "$output_path")"

    sed \
        -e "s|__PROJECT_NAME__|${PROJECT_NAME}|g" \
        -e "s|__DISTRIBUTION_NAME__|${DISTRIBUTION_NAME}|g" \
        -e "s|__PACKAGE_NAME__|${PACKAGE_NAME}|g" \
        -e "s|__CLI_NAME__|${CLI_NAME}|g" \
        -e "s|__PACKAGE_DIR__|${PACKAGE_DIR}|g" \
        -e "s|__PACKAGE_PATH__|${PACKAGE_PATH}|g" \
        -e "s|__SOURCE_ROOT__|${SOURCE_ROOT}|g" \
        -e "s|__TYPE_TARGETS__|${TYPE_TARGETS}|g" \
        -e "s|__COVERAGE_SOURCE__|${COVERAGE_SOURCE}|g" \
        -e "s|__PYTHON_VERSION__|${PYTHON_VERSION}|g" \
        -e "s|__PY_TARGET__|${PY_TARGET}|g" \
        -e "s|__PROFILE__|${PROFILE}|g" \
        -e "s|__LAYOUT__|${LAYOUT}|g" \
        "$template_path" > "$output_path"
}

copy_template() {
    local template_path="$1"
    local output_path="$2"

    mkdir -p "$(dirname "$output_path")"
    cp "$template_path" "$output_path"
}
