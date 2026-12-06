import os
from pathlib import Path
import subprocess
import sys


def _configure_console() -> None:
    for stream in (sys.stdin, sys.stdout, sys.stderr):
        if stream is not None and hasattr(stream, "reconfigure"):
            stream.reconfigure(encoding="utf-8", errors="replace")


def _ca_certificate() -> tuple[Path, str]:
    from cryptography import x509
    from cryptography.hazmat.primitives import hashes
    from mitmproxy import certs
    from mitmproxy.options import CONF_BASENAME, CONF_DIR, KEY_SIZE

    conf_dir = Path(os.path.expanduser(CONF_DIR))
    store = certs.CertStore.from_store(
        path=conf_dir,
        basename=CONF_BASENAME,
        key_size=KEY_SIZE,
    )
    cert_path = conf_dir / f"{CONF_BASENAME}-ca-cert.pem"
    if not cert_path.is_file():
        cert_path.write_bytes(store.default_ca.to_pem())

    certificate = x509.load_pem_x509_certificate(cert_path.read_bytes())
    constraints = certificate.extensions.get_extension_for_class(
        x509.BasicConstraints
    ).value
    common_names = certificate.subject.get_attributes_for_oid(
        x509.NameOID.COMMON_NAME
    )
    if (
        not constraints.ca
        or certificate.subject != certificate.issuer
        or not common_names
        or common_names[0].value != CONF_BASENAME
    ):
        raise ValueError(f"拒绝安装非预期的 mitmproxy 根证书：{cert_path}")

    thumbprint = certificate.fingerprint(hashes.SHA1()).hex().upper()
    return cert_path, thumbprint


def _run_certutil(*args: str) -> subprocess.CompletedProcess[str]:
    return subprocess.run(
        ["certutil.exe", "-user", *args],
        capture_output=True,
        text=True,
        check=False,
    )


def _is_trusted(thumbprint: str) -> bool:
    result = _run_certutil("-store", "Root", thumbprint)
    if result.returncode == 0:
        return True

    output = f"{result.stdout}\n{result.stderr}"
    missing_certificate_errors = (
        "0X80092004",
        "CRYPT_E_NOT_FOUND",
        "0X80090011",
        "NTE_NOT_FOUND",
    )
    if any(error in output.upper() for error in missing_certificate_errors):
        return False
    raise RuntimeError(f"无法检查根证书存储：{output.strip()}")


def _ensure_trusted(cert_path: Path, thumbprint: str) -> None:
    if _is_trusted(thumbprint):
        print("mitmproxy 根证书已安装。")
        return

    formatted_thumbprint = ":".join(
        thumbprint[index : index + 2] for index in range(0, len(thumbprint), 2)
    )
    print("首次运行需要安装 mitmproxy 根证书到当前 Windows 用户。")
    print("此操作会让本机信任此代理签发的 HTTPS 证书。")
    print(f"证书 SHA-1 指纹：{formatted_thumbprint}")
    if input("确认安装？输入 Y 继续，其他输入退出：").strip().upper() != "Y":
        raise RuntimeError("未安装根证书，语言辅助已取消。")

    result = _run_certutil("-addstore", "-f", "Root", str(cert_path))
    if result.returncode != 0:
        raise RuntimeError(f"安装根证书失败：{result.stdout}\n{result.stderr}".strip())
    print("根证书已安装。")


def _remove_certificate() -> None:
    from mitmproxy.options import CONF_BASENAME, CONF_DIR

    conf_dir = Path(os.path.expanduser(CONF_DIR))
    ca_file = conf_dir / f"{CONF_BASENAME}-ca.pem"
    if not ca_file.is_file():
        print("未找到 mitmproxy 根证书，无需移除。")
        return

    cert_path, thumbprint = _ca_certificate()
    if not _is_trusted(thumbprint):
        print("mitmproxy 根证书当前未安装。")
        return

    result = _run_certutil("-delstore", "Root", thumbprint)
    if result.returncode != 0:
        raise RuntimeError(f"移除根证书失败：{result.stdout}\n{result.stderr}".strip())
    print(f"已从当前 Windows 用户的根证书存储移除：{cert_path.name}")


def main() -> None:
    _configure_console()

    if sys.argv[1:] == ["--remove-certificate"]:
        _remove_certificate()
        return

    if sys.argv[1:]:
        raise ValueError("未知参数。移除根证书请使用 --remove-certificate。")

    cert_path, thumbprint = _ca_certificate()
    _ensure_trusted(cert_path, thumbprint)

    bundle_dir = Path(getattr(sys, "_MEIPASS", Path(__file__).resolve().parent))
    addon = bundle_dir / "switch_language.py"
    if not addon.is_file():
        raise FileNotFoundError(f"找不到语言辅助脚本：{addon}")

    sys.argv = ["mitmdump", "--mode", "local", "-s", str(addon), "-k"]
    from mitmproxy.tools.main import mitmdump

    mitmdump()


if __name__ == "__main__":
    main()
