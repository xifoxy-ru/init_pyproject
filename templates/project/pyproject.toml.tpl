[project]
name = "__PACKAGE_NAME__"
version = "0.1.0"
description = "Python project initialized with uv."
readme = "README.md"
requires-python = ">=__PYTHON_VERSION__"
dependencies = []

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

[tool.black]
line-length = 88
target-version = ["__PY_TARGET__"]

[tool.isort]
profile = "black"
line_length = 88

[tool.ruff]
line-length = 88
target-version = "__PY_TARGET__"

[tool.ruff.lint]
select = ["E", "F", "W", "I", "B"]
ignore = []

[tool.pylint.main]
disable = [
    "missing-module-docstring",
    "missing-function-docstring",
    "missing-class-docstring",
    "too-few-public-methods",
]

[tool.pylint.format]
max-line-length = 88

[tool.mypy]
python_version = "__PYTHON_VERSION__"
mypy_path = "src"
explicit_package_bases = true
strict = false
ignore_missing_imports = true
warn_unused_ignores = true
warn_return_any = true
warn_unused_configs = true

[tool.pytest.ini_options]
testpaths = ["tests"]
pythonpath = ["src"]
addopts = "-v"

[tool.coverage.run]
source = ["src"]
branch = true

[tool.coverage.report]
show_missing = true
skip_covered = true
