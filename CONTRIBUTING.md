# Contributing to Aether

Thank you for helping make **Aether** faster, safer, and easier to run everywhere.

## Development Prerequisites

- [Blood](https://github.com/anomalyco/blood) **0.0.19** (pinned in `package.lock` and `.github/actions/setup-blood/action.yml`)
- Optional: [Vein](https://github.com/207studio-oss/vein) content-addressed build cache (`vein blood ...`)
- Python 3 (for running the Polyglot benchmark harness in `bench/`)
- Optional: Go / Node.js / Rust if running multi-language Polyglot exercises

## Local Workflow

```sh
# 1. Fetch verified dependencies pinned in package.lock
blood pkg fetch

# 2. Type-check the 10-crate workspace
blood check

# 3. Run all workspace unit & integration tests (736 tests on macOS arm64 and Linux x86_64)
blood test

# 4. Enforce zero-comment Blood style rule across crates/
if git grep -nE '(^|[[:space:]])//|/\*' -- crates/ \
  | grep -vE '(https?://|blob://|"://"|127\.0\.0\.1|\\\\\?\\)' \
  | grep -vE '"[^"]*(//|/\*)[^"]*"'; then
  echo "Found disallowed Blood comments"; exit 1
else
  echo "OK"
fi

# 5. Build optimized release binary & run host microbenchmarks
sh .github/workflows/identity.sh stamp
blood build aether_cli.main --release --opt z -o aether
./aether --version
./aether bench
./aether doctor
```

## Engineering Rules

1. **Zero inline prose comments in Blood source files**: CI enforces zero `//` and `/* */` comments under `crates/`. Keep names, types, small helper functions, and tests self-documenting. Put rationale or external constraints in the commit body (`Why: path::symbol — reason`).
2. **Atomic persistence**: Persistent state writes must use temp-file + fsync + atomic rename with owner-only permissions (`0600` for vault secrets on Unix).
3. **Commercial AuthBoundary discipline**: Never read or import private credentials from first-party CLIs (`~/.codex/auth.json`, Keychain entries, etc.). Use documented OAuth PKCE / Device flows, user-provided API keys, or explicit subprocess wrappers.
4. **Tests required**: Include regression tests for every bug fix, parser change, and auth/wire/sandbox/platform edge case.

## Pull Requests

- Target the `main` branch with a focused, minimal diff.
- Include the exact command outputs you ran (`blood check`, `blood test`, `./aether bench`, `./aether doctor`).
