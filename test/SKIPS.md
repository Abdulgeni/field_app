# Skipped tests

8 tests are currently skipped. Each is a deliberate gate for a feature
that is documented as a known deviation in STATE.md. Adding a skip
requires adding an entry here AND updating the baseline in
`.github/workflows/skip-guard.yml`.

| File | Line | Reason | Unblocks when |
|---|---|---|---|
| `test/app/bootstrap_test.dart` | 65 | Encryption fallback path not implemented | Loop 20 (encryption at rest) |
| `test/app/bootstrap_test.dart` | 77 | Same | Loop 20 |
| `test/app/bootstrap_test.dart` | 89 | Same | Loop 20 |
| `test/db/encrypted_database_test.dart` | 86 | Database opens without encryption | Loop 20 |
| `test/db/encrypted_database_test.dart` | 107 | Cipher pragma returns empty on plain SQLite | Loop 20 |
| `test/db/encrypted_database_test.dart` | 129 | Wrong key detection requires cipher | Loop 20 |
| `test/db/encrypted_database_test.dart` | 145 | Cipher version probing | Loop 20 |
| `test/db/encrypted_database_test.dart` | 167 | File header is not "SQLite format 3" | Loop 20 |

All 8 are gated on `_skipUnlessCipher` — they run when
`PRAGMA cipher_version` returns non-empty, i.e. when `sqlite3mc`
is linked into the build. That is currently disabled (documented
in STATE.md); Loop 20 restores it.
