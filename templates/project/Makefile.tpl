UV := uv
PACKAGE := __PACKAGE_NAME__
CLI := __CLI_NAME__
TYPE_TARGETS := __TYPE_TARGETS__

.PHONY: sync sync-prod run run-module run-cli run-input test lint format type coverage check build dist update-hooks clean

sync:
	$(UV) sync

sync-prod:
	$(UV) sync --no-dev

run:
	$(UV) run python main.py

run-module:
	$(UV) run python -m $(PACKAGE)

run-cli:
	$(UV) run $(CLI)

run-input:
	$(UV) run python main.py < input.txt

test:
	$(UV) run pytest

lint:
	$(UV) run ruff check .
	$(UV) run pylint $(TYPE_TARGETS) tests

format:
	$(UV) run black .
	$(UV) run isort .

type:
	$(UV) run mypy $(TYPE_TARGETS)

coverage:
	$(UV) run coverage run -m pytest
	$(UV) run coverage report -m

check:
	$(UV) run python -c "import $(PACKAGE); print($(PACKAGE).__name__)"
	$(UV) run python main.py
	$(UV) run python -m $(PACKAGE)
	$(UV) run $(CLI)
	$(UV) run black --check .
	$(UV) run isort --check-only .
	$(UV) run ruff check .
	$(UV) run mypy $(TYPE_TARGETS)
	$(UV) run pytest

build:
	$(MAKE) format
	$(MAKE) check

dist:
	$(UV) build

update-hooks:
	./scripts/update_hooks.sh

clean:
	find . -type d -name "__pycache__" -exec rm -rf {} +
	find . -type d -name ".pytest_cache" -exec rm -rf {} +
	find . -type d -name ".mypy_cache" -exec rm -rf {} +
	find . -type d -name ".ruff_cache" -exec rm -rf {} +
	rm -rf htmlcov .coverage dist build *.egg-info src/*.egg-info
