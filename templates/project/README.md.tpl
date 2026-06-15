# __PROJECT_NAME__

Python project initialized with uv.

## Project info

| Item | Value |
|---|---|
| Python | __PYTHON_VERSION__ |
| Distribution name | `__DISTRIBUTION_NAME__` |
| Package name | `__PACKAGE_NAME__` |
| CLI name | `__CLI_NAME__` |
| Layout | `__LAYOUT__` |
| Build backend | `hatchling` |

## Structure

```text
.
├── main.py
├── pyproject.toml
├── Makefile
├── __PACKAGE_DIR__/
│   ├── __init__.py
│   ├── __main__.py
│   ├── app.py
│   └── cli.py
└── tests/
    └── test_app.py
```

## Run

```bash
uv run python main.py
uv run python -m __PACKAGE_NAME__
uv run __CLI_NAME__
```

Or use Makefile:

```bash
make run
make run-module
make run-cli
```

## Input file run

```bash
uv run python main.py < input.txt
make run-input
```

## Development

```bash
uv sync
make test
make format
make check
```

## Dependencies

Runtime dependency:

```bash
uv add requests
```

Development dependency:

```bash
uv add --dev pytest
```

## Build package

```bash
uv build
make dist
```
