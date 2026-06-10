UV := uv
PYTHON := .venv/bin/python
BLACK := .venv/bin/black
ISORT := .venv/bin/isort
RUFF := .venv/bin/ruff
PYLINT := .venv/bin/pylint
PYTEST := .venv/bin/pytest
MYPY := .venv/bin/mypy
COVERAGE := .venv/bin/coverage
PACKAGE := __PACKAGE_NAME__

.PHONY: sync sync-prod run run-module run-input test lint format type coverage check build update-hooks clean

sync:
	$(UV) sync

sync-prod:
	$(UV) sync --no-dev

run:
	PYTHONPATH=src $(PYTHON) main.py

run-module:
	PYTHONPATH=src $(PYTHON) -m $(PACKAGE)

run-input:
	PYTHONPATH=src $(PYTHON) main.py < input.txt

test:
	PYTHONPATH=src $(PYTEST)

lint:
	$(RUFF) check .
	$(PYLINT) src tests main.py scripts

format:
	$(BLACK) .
	$(ISORT) .

type:
	MYPYPATH=src $(MYPY) src main.py scripts

coverage:
	$(COVERAGE) run -m pytest
	$(COVERAGE) report -m

check:
	$(BLACK) --check .
	$(ISORT) --check-only .
	$(RUFF) check .
	$(PYLINT) src tests main.py scripts
	MYPYPATH=src $(MYPY) src main.py scripts
	PYTHONPATH=src $(PYTEST)

build:
	$(MAKE) format
	$(MAKE) check

update-hooks:
	./scripts/update_hooks.sh

clean:
	find . -type d -name "__pycache__" -exec rm -rf {} +
	find . -type d -name ".pytest_cache" -exec rm -rf {} +
	find . -type d -name ".mypy_cache" -exec rm -rf {} +
	find . -type d -name ".ruff_cache" -exec rm -rf {} +
	rm -rf htmlcov .coverage
