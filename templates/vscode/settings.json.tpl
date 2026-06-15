{
  "python.defaultInterpreterPath": "${workspaceFolder}/.venv/bin/python",
  "python.terminal.activateEnvironment": true,

  "python.analysis.typeCheckingMode": "basic",
  "python.analysis.extraPaths": [
    "${workspaceFolder}/__SOURCE_ROOT__"
  ],

  "editor.formatOnSave": true,
  "editor.defaultFormatter": "ms-python.black-formatter",

  "[python]": {
    "editor.defaultFormatter": "ms-python.black-formatter",
    "editor.formatOnSave": true,
    "editor.codeActionsOnSave": {
      "source.organizeImports": "explicit"
    }
  },

  "editor.codeActionsOnSave": {
    "source.organizeImports": "explicit"
  },

  "black-formatter.args": [
    "--line-length",
    "88"
  ],

  "isort.args": [
    "--profile",
    "black"
  ],

  "pylint.enabled": true,
  "pylint.args": [
    "--max-line-length=88"
  ],

  "ruff.configuration": "${workspaceFolder}/pyproject.toml",

  "python.testing.pytestEnabled": true,
  "python.testing.unittestEnabled": false,
  "python.testing.pytestArgs": [
    "tests"
  ],

  "files.exclude": {
    "**/__pycache__": true,
    "**/.pytest_cache": true,
    "**/.mypy_cache": true,
    "**/.ruff_cache": true
  }
}
