from pathlib import Path
import runpy
import sys


def main() -> int:
    input_path = Path("input.txt")

    if not input_path.exists():
        raise FileNotFoundError("input.txt 파일이 없습니다.")

    with input_path.open("r", encoding="utf-8") as file:
        sys.stdin = file
        runpy.run_path("main.py", run_name="__main__")

    return 0


if __name__ == "__main__":
    raise SystemExit(main())
