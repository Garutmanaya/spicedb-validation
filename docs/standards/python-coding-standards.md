# Python Coding Standards

## Language and tooling

- Python for validation probes.
- Manage dependencies with uv, `pyproject.toml` and a lockfile.
- Keep the virtual environment under `SPICEDB_HOME`. Do not install project dependencies globally.

## Conventions

- Place executable logic in `main()` and use an `if __name__ == "__main__"` guard.
- Keep reusable operations in functions; avoid duplicating logic.
- Use `pathlib.Path` for filesystem operations.
- Read runtime configuration from the configured environment. Follow `project-structure.md` for file placement.
- Handle expected exceptions explicitly and return a nonzero exit status on failure.
- Close network connections and channels even when operations fail.

## Security

- Follow `security-standards.md` for credential handling and transport security.
- Read credentials from configured secret files; never include secret values in diagnostic output.
- Report failures without exposing credentials or sensitive response content.
