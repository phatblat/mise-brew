# BackendUninstall Hook Design

## Summary

Implement `PLUGIN:BackendUninstall(ctx)` in `hooks/backend_uninstall.lua` to clean up Homebrew artifacts when mise removes a tool version. This completes the plugin's lifecycle — install creates brew kegs and tap formulae, uninstall removes them.

## Trigger

Called by mise during any of:
- `mise uninstall brew:tool@version`
- `mise unuse brew:tool@version` (removes from config, then prunes)
- `mise prune` (bulk removal of unused versions)

Mise handles removing its own install path. The hook is responsible for brew-side cleanup only.

## Context

The `ctx` parameter provides (matching `BackendInstall`):
- `ctx.tool` — formula name (e.g., `jq`)
- `ctx.version` — version string (e.g., `1.7.1`)
- `ctx.install_path` — mise's install directory (not needed for uninstall)

## Cleanup Steps

### 1. Uninstall the brew keg

```
brew uninstall mise-brew/versions/tool@version
```

Wrapped in `pcall` — the formula may already be gone (manual `brew uninstall`, failed prior install). A missing keg is not an error.

### 2. Remove the extracted formula file

Delete `<tap_path>/Formula/tool@version.rb` directly using `file.exists` + `os.remove`. The tap path is resolved via `brew --repository mise-brew/versions`.

Skip silently if the file doesn't exist.

### 3. Untap if empty

After removing the formula file, check if the `Formula/` directory is empty. If no `.rb` files remain, run `brew untap mise-brew/versions` to remove the tap entirely.

Wrapped in `pcall` — if untap fails (e.g., another process is using it), this is non-fatal.

## Error Handling

All three steps use `pcall` for brew commands, matching the defensive pattern in `backend_install.lua`. The only hard error would be if `brew` itself is not found, but this is unlikely at uninstall time (it was present at install time).

No error is raised if artifacts are already gone — idempotent cleanup.

## Shared Constants

`TAP_NAME = "mise-brew/versions"` is duplicated from `backend_install.lua`. Both files define it as a local. This is acceptable for now — extracting shared config adds complexity for a two-file constant.

## File

`hooks/backend_uninstall.lua` — new file, following the naming convention of the other hooks.

## Dependencies

Uses mise built-in modules: `cmd`, `file`. Same as `backend_install.lua`.

## Testing

Extend the existing integration test (`mise-tasks/test`) to add an uninstall step after the install verification:

1. Run `mise uninstall brew:jq@1.7.1`
2. Verify the keg is gone (`brew --cellar jq@1.7.1` should fail or directory should not exist)
3. Verify the formula file is gone from the tap
4. Verify the tap is removed (since jq is the only extracted formula in the test)
