from __future__ import annotations

import re
import subprocess
from pathlib import Path


CONFIG_PATH = Path(".pre-commit-config.yaml")

REPOS = {
    "https://github.com/psf/black": r"^\d+\.\d+\.\d+$",
    "https://github.com/pycqa/isort": r"^\d+\.\d+\.\d+$",
    "https://github.com/astral-sh/ruff-pre-commit": r"^v\d+\.\d+\.\d+$",
    "https://github.com/pre-commit/mirrors-mypy": r"^v\d+\.\d+\.\d+$",
}


def version_key(tag: str) -> tuple[int, ...]:
    normalized = tag.removeprefix("v")
    return tuple(int(part) for part in normalized.split("."))


def list_tags(repo_url: str) -> list[str]:
    result = subprocess.run(
        ["git", "ls-remote", "--tags", repo_url],
        check=True,
        capture_output=True,
        text=True,
    )

    tags: list[str] = []

    for line in result.stdout.splitlines():
        ref = line.split()[-1]
        tag = ref.removeprefix("refs/tags/")

        if "^{}" in tag:
            continue

        tags.append(tag)

    return tags


def latest_stable_tag(repo_url: str, pattern: str) -> str:
    regex = re.compile(pattern)
    tags = [tag for tag in list_tags(repo_url) if regex.match(tag)]

    if not tags:
        raise RuntimeError(f"stable tag를 찾지 못했습니다: {repo_url}")

    return sorted(tags, key=version_key)[-1]


def update_config() -> None:
    content = CONFIG_PATH.read_text(encoding="utf-8")
    lines = content.splitlines()

    current_repo: str | None = None
    updated_lines: list[str] = []

    latest_by_repo = {
        repo: latest_stable_tag(repo, pattern)
        for repo, pattern in REPOS.items()
    }

    for line in lines:
        stripped = line.strip()

        if stripped.startswith("- repo: "):
            current_repo = stripped.removeprefix("- repo: ").strip()
            updated_lines.append(line)
            continue

        if stripped.startswith("rev: ") and current_repo in latest_by_repo:
            indent = line[: len(line) - len(line.lstrip())]
            updated_lines.append(f"{indent}rev: {latest_by_repo[current_repo]}")
            continue

        updated_lines.append(line)

    CONFIG_PATH.write_text("\n".join(updated_lines) + "\n", encoding="utf-8")

    for repo, tag in latest_by_repo.items():
        print(f"{repo} -> {tag}")


def main() -> None:
    if not CONFIG_PATH.exists():
        raise FileNotFoundError(".pre-commit-config.yaml 파일이 없습니다.")

    update_config()


if __name__ == "__main__":
    main()
