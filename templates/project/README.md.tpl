# __PROJECT_NAME__

## Overview

This project was initialized with a modular uv-based Python project initializer.

## Structure

```text
.
├── main.py
├── src/
│   └── __PACKAGE_NAME__/
│       ├── __init__.py
│       ├── __main__.py
│       ├── app.py
│       └── cli.py
└── tests/
    └── test_app.py
```

## Run

```bash
make run
```

Module execution is also supported:

```bash
make run-module
```

## Run with stdin input

```bash
make run-input
```

## Dependency model

Runtime dependencies:

```bash
uv add requests
```

Development dependencies:

```bash
uv add --dev pytest
```

Development sync:

```bash
uv sync
```

Production-style sync:

```bash
uv sync --no-dev
```

## Common commands

```bash
make sync
make sync-prod
make run
make run-module
make run-input
make test
make format
make lint
make type
make coverage
make check
make build
make update-hooks
make clean
```

## Build shortcut

VSCode `Cmd + Shift + B` runs:

```bash
make build
```

In this Python project, `build` means:

```text
format + check
```
