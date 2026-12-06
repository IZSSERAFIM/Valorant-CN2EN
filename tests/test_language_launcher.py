import subprocess
import unittest
from unittest.mock import patch

import language_launcher


class CertificateLookupTests(unittest.TestCase):
    @patch.object(
        language_launcher,
        "_run_certutil",
        return_value=subprocess.CompletedProcess(
            args=[],
            returncode=1,
            stdout='Root "受信任的根证书颁发机构"',
            stderr="CertUtil: 0x80090011 NTE_NOT_FOUND",
        ),
    )
    def test_missing_certificate_is_not_an_error(self, _run_certutil):
        self.assertFalse(language_launcher._is_trusted("A" * 40))

    @patch.object(
        language_launcher,
        "_run_certutil",
        return_value=subprocess.CompletedProcess(
            args=[],
            returncode=1,
            stdout="",
            stderr="Access denied",
        ),
    )
    def test_unexpected_certificate_store_error_is_reported(self, _run_certutil):
        with self.assertRaisesRegex(RuntimeError, "无法检查根证书存储"):
            language_launcher._is_trusted("A" * 40)


if __name__ == "__main__":
    unittest.main()
