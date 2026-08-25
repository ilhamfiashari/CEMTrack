import os
import unittest
from unittest.mock import patch

from fastapi import HTTPException

from app.main import verify_internal_token


class InternalTokenSecurityTest(unittest.TestCase):
    def test_missing_server_token_fails_closed(self):
        with patch.dict(os.environ, {}, clear=True):
            with self.assertRaises(HTTPException) as raised:
                verify_internal_token(None)

        self.assertEqual(raised.exception.status_code, 503)

    def test_missing_or_wrong_client_token_is_unauthorized(self):
        with patch.dict(os.environ, {"AI_INTERNAL_TOKEN": "expected-token"}, clear=True):
            for supplied in (None, "wrong-token"):
                with self.subTest(supplied=supplied):
                    with self.assertRaises(HTTPException) as raised:
                        verify_internal_token(supplied)
                    self.assertEqual(raised.exception.status_code, 401)

    def test_matching_client_token_is_accepted(self):
        with patch.dict(os.environ, {"AI_INTERNAL_TOKEN": "expected-token"}, clear=True):
            verify_internal_token("expected-token")


if __name__ == "__main__":
    unittest.main()
