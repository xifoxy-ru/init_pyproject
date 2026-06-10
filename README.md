# Python Project Initializer

`init_pyproject.sh` is a uv-based Python project initializer for quickly creating a Python CLI / assignment / practice project with a consistent development environment.

## Features

- uv-based Python installation and virtual environment creation
- Runtime and development dependency separation
- `[project.dependencies]` for runtime dependencies
- `[dependency-groups].dev` for development tools
- `uv sync` for development setup
- `uv sync --no-dev` for production-style setup
- Python target version argument
- Project directory argument
- `prefix-suffix` project names converted to `prefix_suffix` Python package names
- `src/` layout
- `pytest`
- `black`
- `isort`
- `ruff`
- `pylint`
- `mypy`
- `coverage`
- `pre-commit`
- Git repository initialization
- pre-commit hook installation
- stable tag updater for pre-commit hooks
- VSCode settings
- VSCode launch configurations
- VSCode default build task
- `Cmd + Shift + B` → `make build`
- save-time Black formatting
- save-time import organization
- stdin input workflow with `input.txt`

## Files

```text
.
├── init_pyproject.sh
├── install_vscode_python_ext.sh
└── README.md
```

## Requirements

### uv

Install uv first:

```bash
curl -LsSf https://astral.sh/uv/install.sh | sh
exec $SHELL
uv --version
```

### VSCode CLI

Check whether the `code` command is available:

```bash
code --version
```

If not, open VSCode and run:

```text
Cmd + Shift + P
Shell Command: Install 'code' command in PATH
```

## Install VSCode extensions

Run once per machine:

```bash
chmod +x install_vscode_python_ext.sh
./install_vscode_python_ext.sh
```

Installed extensions:

| Extension | Role |
|---|---|
| `ms-python.python` | Python support, interpreter selection, test discovery |
| `ms-python.vscode-pylance` | type analysis, autocomplete, import analysis |
| `ms-python.debugpy` | Python debugging |
| `ms-python.pylint` | Pylint integration |
| `ms-python.black-formatter` | Black formatting |
| `ms-python.isort` | import sorting |
| `charliermarsh.ruff` | Ruff linting |
| `njpwerner.autodocstring` | docstring helper |
| `streetsidesoftware.code-spell-checker` | spelling checker |

## Usage

```bash
chmod +x init_pyproject.sh
./init_pyproject.sh 3.11 ./my_project
```

Example:

```bash
./init_pyproject.sh 3.12 ./prefix-suffix
```

This creates:

```text
prefix-suffix/
├── .git/
├── .python-version
├── .venv/
├── .vscode/
│   ├── extensions.json
│   ├── launch.json
│   ├── settings.json
│   └── tasks.json
├── src/
│   └── prefix_suffix/
│       ├── __init__.py
│       └── app.py
├── tests/
│   └── test_app.py
├── scripts/
│   ├── debug_stdin.py
│   ├── update_hooks.py
│   └── update_hooks.sh
├── input.txt
├── .env.example
├── .pre-commit-config.yaml
├── Makefile
├── README.md
├── main.py
├── pyproject.toml
└── uv.lock
```

## Dependency Model

Runtime dependencies go here:

```toml
[project]
dependencies = []
```

Development dependencies go here:

```toml
[dependency-groups]
dev = [
    "black",
    "coverage",
    "isort",
    "mypy",
    "pre-commit",
    "pylint",
    "pytest",
    "ruff",
]
```

Development environment:

```bash
uv sync
```

Production-style environment without development tools:

```bash
uv sync --no-dev
```

## Add dependencies

Runtime dependency:

```bash
uv add requests
```

Development dependency:

```bash
uv add --dev pytest
```

## Common commands

```bash
make sync
make sync-prod
make run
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

## Run

```bash
make run
```

Internally:

```bash
PYTHONPATH=src .venv/bin/python main.py
```

## Run with stdin input

```bash
make run-input
```

Internally:

```bash
PYTHONPATH=src .venv/bin/python main.py < input.txt
```

This is useful for assignment-style input such as:

```python
value = input()
```

## Format

```bash
make format
```

Runs:

```bash
black .
isort .
```

## Check

```bash
make check
```

Runs format checks, lint checks, type checks, and tests.

Important distinction:

```text
make format → modifies files
make check  → checks files without modifying them
```

## Build

```bash
make build
```

Python does not normally have a C-like compile build step.

In this project, `build` means:

```text
format + check
```

So:

```bash
make build
```

runs:

```bash
make format
make check
```

## VSCode build shortcut

`.vscode/tasks.json` configures the default build task.

In VSCode:

```text
Cmd + Shift + B
```

runs:

```bash
make build
```

## VSCode save behavior

`.vscode/settings.json` enables:

- Black on save
- import organization on save
- `.venv/bin/python` as the default interpreter
- `src/` as an analysis path for Pylance

Relevant settings:

```json
{
  "python.defaultInterpreterPath": "${workspaceFolder}/.venv/bin/python",
  "editor.formatOnSave": true,
  "editor.defaultFormatter": "ms-python.black-formatter",
  "editor.codeActionsOnSave": {
    "source.organizeImports": "explicit"
  }
}
```

## Debugging

`.vscode/launch.json` includes:

- current file execution
- `main.py` execution
- `main.py < input.txt` execution through `scripts/debug_stdin.py`

## Pre-commit

Install happens automatically during project initialization:

```bash
pre-commit install
```

To update hook versions:

```bash
make update-hooks
```

This project uses `scripts/update_hooks.py` to select stable tags and avoid accidental prerelease upgrades.

## Why uv?

uv helps avoid system Python pollution and Homebrew-managed Python conflicts.

This initializer uses:

```bash
uv python install <version>
uv python pin <version>
uv venv --python <version> .venv
uv sync
```

Runtime packages should be added with `uv add`.
Development tools should be added with `uv add --dev`.

The generated Makefile calls `.venv/bin/...` commands directly, so most commands work even without manually activating the virtual environment.

## Git

The initializer runs:

```bash
git init
```

automatically.

This is useful because `pre-commit` expects the project to be inside a Git repository.


## Why uv dependency groups?

`uv add --dev` installs development tools in the development environment, but records them separately from runtime dependencies.

That means:

```bash
uv sync
```

installs runtime + dev dependencies.

```bash
uv sync --no-dev
```

installs runtime dependencies only.

This keeps production-style environments lighter and cleaner.
