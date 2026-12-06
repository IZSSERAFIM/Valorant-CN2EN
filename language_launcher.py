from pathlib import Path
import sys


def main() -> None:
    bundle_dir = Path(getattr(sys, "_MEIPASS", Path(__file__).resolve().parent))
    addon = bundle_dir / "switch_language.py"
    if not addon.is_file():
        raise FileNotFoundError(f"找不到语言辅助脚本：{addon}")

    sys.argv = ["mitmdump", "--mode", "local", "-s", str(addon), "-k"]
    from mitmproxy.tools.main import mitmdump

    mitmdump()


if __name__ == "__main__":
    main()
