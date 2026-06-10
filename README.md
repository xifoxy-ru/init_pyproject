# Python Project Initializer

Modular uv-based Python project initializer.

## Design goals

- 사람이 읽기 좋은 코드
- 하나의 진입점
- 내부 모듈 분리
- 템플릿 기반 파일 생성
- uv 기반 Python/runtime/dev dependency 관리
- VSCode 개발 경험 자동 구성
- 모듈 실행 구조 지원

## Repository structure

```text
.
├── init_pyproject.sh
├── install_vscode_python_ext.sh
├── lib/
│   ├── args.sh
│   ├── checks.sh
│   ├── git.sh
│   ├── log.sh
│   ├── names.sh
│   ├── project.sh
│   ├── render.sh
│   └── uv.sh
└── templates/
    ├── project/
    ├── scripts/
    └── vscode/
```

## Usage

```bash
chmod +x init_pyproject.sh
./init_pyproject.sh 3.11 ./my_project
```

With options:

```bash
./init_pyproject.sh 3.11 ./my_project --profile full
./init_pyproject.sh 3.11 ./my_project --profile cli --no-pre-commit
./init_pyproject.sh 3.11 ./my_project --no-vscode
```

## Profiles

| Profile | Purpose |
|---|---|
| `basic` | Minimal Python src/test structure |
| `cli` | CLI-oriented project with stdin input helper |
| `full` | Full development setup. Default |

## Generated Python structure

```text
my_project/
├── main.py
├── src/
│   └── my_project/
│       ├── __init__.py
│       ├── __main__.py
│       ├── app.py
│       └── cli.py
└── tests/
    └── test_app.py
```

The generated project supports both:

```bash
make run
make run-module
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

## VSCode build shortcut

The generated `.vscode/tasks.json` maps:

```text
Cmd + Shift + B
```

to:

```bash
make build
```

In this project, `build` means:

```text
format + check
```

## Install VSCode extensions

```bash
chmod +x install_vscode_python_ext.sh
./install_vscode_python_ext.sh
```
