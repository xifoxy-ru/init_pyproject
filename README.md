# Python Project Initializer

`uv` 기반 Python 프로젝트 초기화 스크립트입니다.

프로젝트 생성 직후 바로 실행 가능한 구조를 목표로 합니다. 기본값은 실무형 `src` 레이아웃이며, 필요하면 `flat` 레이아웃도 선택할 수 있습니다.

## 핵심 목표

- `uv run python main.py`가 생성 직후 바로 동작
- `src` / `flat` 레이아웃 선택 지원
- hatchling 기반 빌드 가능한 패키지 구조
- `main.py`, `python -m package`, CLI 명령 실행 지원
- Makefile, VSCode, pytest, ruff, black, isort, mypy, pylint 기본 구성
- 사람이 직접 쓰기에도, coding agent에게 맡기기에도 편한 명령 구조

## 빠른 시작

```bash
chmod +x init_pyproject.sh
./init_pyproject.sh 3.11 ./my-app
```

기본값은 아래와 같습니다.

```text
profile = full
layout  = src
backend = hatchling
```

생성 후:

```bash
cd my-app
uv run python main.py
make check
```

## 대화형 실행

인자 없이 실행하거나 `--interactive` 옵션을 주면 메뉴로 선택할 수 있습니다.

```bash
./init_pyproject.sh
```

```bash
./init_pyproject.sh --interactive
```

대화형 모드에서는 방향키와 Enter로 주요 옵션을 선택합니다.

선택 항목:

- 프로젝트 폴더
- Python 버전
- profile: `full`, `cli`, `basic`
- layout: `src`, `flat`
- Git 초기화 여부
- VSCode 설정 생성 여부
- 초기 검사 실행 여부
- pre-commit hook 설치 여부

## CLI 실행

자동화나 coding agent에게 맡길 때는 CLI 인자를 쓰는 편이 좋습니다.

```bash
./init_pyproject.sh 3.11 ./my-app --profile full --layout src
```

옵션 순서는 바뀌어도 됩니다.

```bash
./init_pyproject.sh --layout flat --profile cli 3.11 ./my-app
```

```bash
./init_pyproject.sh --profile basic 3.12 ./quick-script --layout flat --no-pre-commit
```

단, 옵션명에는 `--`를 붙여야 합니다.

```bash
# 정상
./init_pyproject.sh 3.11 ./my-app --profile full --layout flat

# 비권장 / 미지원
./init_pyproject.sh 3.11 ./my-app profile full layout flat
```

## 옵션

```text
--profile <basic|cli|full>  Project profile. Default: full
--layout <src|flat>         Python package layout. Default: src
--no-git                    Do not run git init
--no-vscode                 Do not create .vscode files
--no-pre-commit             Do not create/install pre-commit hooks
--no-checks                 Skip initial smoke/quality checks
-i, --interactive           Choose options with a keyboard menu
-h, --help                  Show help message
```

## Profile

| Profile | 목적 | 특징 |
|---|---|---|
| `basic` | 최소 Python 프로젝트 | pre-commit 비활성화, 기본 테스트 구조 |
| `cli` | CLI 연습/과제용 | stdin 입력 helper 포함 |
| `full` | 실무형 기본값 | VSCode, 품질 도구, pre-commit, 검사 흐름 포함 |

## Layout

### `src` layout

기본값입니다. 패키지 코드가 `src/<package_name>/` 아래에 생성됩니다.

```text
my-app/
├── main.py
├── pyproject.toml
├── Makefile
├── README.md
├── input.txt
├── src/
│   └── my_app/
│       ├── __init__.py
│       ├── __main__.py
│       ├── app.py
│       └── cli.py
├── tests/
│   └── test_app.py
└── scripts/
```

검증 기준:

```bash
uv run python main.py
uv run python -m my_app
uv run my-app
uv build
```

### `flat` layout

`src` 레이어 없이 루트 바로 아래에 패키지를 생성합니다.

```text
my-app/
├── main.py
├── pyproject.toml
├── Makefile
├── README.md
├── input.txt
├── my_app/
│   ├── __init__.py
│   ├── __main__.py
│   ├── app.py
│   └── cli.py
├── tests/
│   └── test_app.py
└── scripts/
```

검증 기준:

```bash
uv run python main.py
uv run python -m my_app
uv run my-app
uv build
```

## 생성된 프로젝트 명령

생성된 프로젝트 안에서는 아래 명령을 사용할 수 있습니다.

```bash
make run          # uv run python main.py
make run-module   # uv run python -m <package_name>
make run-cli      # uv run <cli_name>
make run-input    # uv run python main.py < input.txt
make test         # uv run pytest
make lint         # ruff + pylint
make format       # black + isort
make type         # mypy
make check        # smoke + format check + lint + type + test
make build        # make check + uv build
```

직접 실행도 가능합니다.

```bash
uv run python main.py
uv run python -m <package_name>
uv run <cli_name>
uv build
```

## 이름 정책

`my-app`을 생성할 때 기준입니다.

| 구분 | 값 |
|---|---|
| 프로젝트 디렉토리 | `my-app` |
| distribution name | `my-app` |
| Python package name | `my_app` |
| CLI name | `my-app` |
| 가상환경 디렉토리 | `.venv` |
| 활성화 프롬프트 | `(my-app)` |

가상환경 폴더명은 `.venv`로 유지합니다. VSCode, uv, Python 도구들이 가장 흔하게 기대하는 경로이기 때문입니다. 대신 활성화 프롬프트는 프로젝트 이름으로 표시합니다.

## hatchling build

이 initializer는 기본적으로 hatchling을 사용합니다.

생성되는 `pyproject.toml`에는 아래 설정이 포함됩니다.

```toml
[build-system]
requires = ["hatchling"]
build-backend = "hatchling.build"

[tool.hatch.build.targets.wheel]
packages = ["<package_path>"]
```

이 설정 때문에 `src` 레이아웃에서도 `PYTHONPATH=src` 우회 없이 실행할 수 있습니다.

```bash
uv run python main.py
uv run python -m <package_name>
uv run <cli_name>
```

## 의존성 관리

런타임 의존성 추가:

```bash
uv add requests
```

개발 의존성 추가:

```bash
uv add --dev pytest
```

개발 환경 동기화:

```bash
uv sync
```

운영 형태 동기화:

```bash
uv sync --no-dev
```

## VSCode 확장 설치

선택적으로 VSCode Python 관련 확장을 설치할 수 있습니다.

```bash
chmod +x install_vscode_python_ext.sh
./install_vscode_python_ext.sh
```

생성된 프로젝트의 `.vscode/tasks.json`에서는 `Cmd + Shift + B`가 `make build`에 연결됩니다.

## 권장 사용 흐름

직접 프로젝트를 만들 때:

```bash
./init_pyproject.sh --interactive
```

coding agent에게 맡길 때:

```bash
./init_pyproject.sh 3.11 ./my-app --profile full --layout src
```

단순한 연습/과제용 flat 구조가 필요할 때:

```bash
./init_pyproject.sh 3.11 ./practice --profile basic --layout flat
```

CLI 프로젝트를 빠르게 만들 때:

```bash
./init_pyproject.sh 3.11 ./todo-cli --profile cli --layout src
```

## 생성 직후 통과해야 하는 기준

`src` 기본 프로젝트 기준으로 아래가 통과하면 정상입니다.

```bash
uv run python main.py
uv run python -m <package_name>
uv run <cli_name>
make check
uv build
```

`make run`만 성공하고 `uv run python main.py`가 실패하면 잘못된 구조입니다.
