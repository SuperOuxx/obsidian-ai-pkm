This directory reserves the native Codex project-agent namespace.

Canonical shared workflow definitions remain in `../skills/`.

Installed vaults should expose those workflows to Codex through:

- `.agents/skills/` -> `../skills`

The repository itself does not store a checked-in symlink here because this Windows checkout has `core.symlinks=false`.
