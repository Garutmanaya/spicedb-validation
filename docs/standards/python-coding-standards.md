# Python coding standards

Python is used by the existing security probe. Use a project-local environment under SPICEDB_HOME, managed with uv and a standard pyproject.toml dependency declaration and lockfile. This is an engineering standard for subsequent implementation, not a new system capability. No additional dependency or quality tool is selected by this reorganization.

Apply the existing project-wide rules for safe input handling, explicit failures, reusable functions, and protection of secrets. Keep generated environment files outside the repository.
