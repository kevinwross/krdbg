# krc-debug (vendored KDBG reader)

`kdbg.h` and `kdbg.cpp` are copied unchanged from KRCompiler:

- Repository: <https://github.com/kevinwross/KRCompiler>
- Commit: `bc6d7be` plus the uncommitted ADR 0067 producer changes (KDBG v1.2;
  the producer side is not committed yet, so the two files carry what the
  working tree has and a later sync must re-copy them from the landed commit)
- Version: KDBG v1.2
- Source paths: `include/krc/debug/kdbg.h`, `src/debug/kdbg.cpp`
- Copied: 2026-11-29
- License: MIT, copied to `LICENSE`

KRCompiler exports the same implementation as `krc::debug`
(`krc-debug.lib`, `include/krc/debug/kdbg.h`, `krc-debug-config.cmake`). krdbg
vendors this exact pair so a bare checkout and CI build without a KRCompiler
installation; it is not a second parser. `src/kdbg/kdbg.cpp` is the only krdbg
code that includes `krc/debug/kdbg.h` and the only place a `KdbgImage` exists.

Do not edit these files. To update, copy the two files from a newer KRCompiler
commit, update this file, and rerun the krdbg gate; the committed parity fixture
(`tests/fixtures/kdbg/`) and `tests/test_kdbg.cpp` catch translation drift.
