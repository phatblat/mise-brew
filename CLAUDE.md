# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## What This Is

A mise backend plugin (Lua) that installs Homebrew formulae as mise-managed tools with version pinning. It uses `brew extract` into a local tap (`mise-brew/versions`) to pin specific formula versions, then copies keg contents to mise's install path.

## Development Commands

```bash
# Setup
mise install                              # Install dev tools (lua, stylua)
mise plugin link --force brew .           # Link plugin locally
just link                                 # Same as above

# Test (installs jq@1.7.1 end-to-end)
just test                                 # or: mise run test

# Format
just format                              # Format Lua + justfile
just format-check                        # Check without modifying

# Explore
just ls-remote tool=jq                   # List available versions
just exec tool=jq version=1.7.1          # Run an installed tool
just tap-list                            # Show extracted formulae
just tap-clean                           # Remove local tap
```

## Architecture

The plugin implements three mise backend hooks in `hooks/`:

- **`backend_list_versions.lua`** — Queries `formulae.brew.sh` API for available versions, including versioned formulae (e.g., `python@3.11`). Returns versions oldest-first.
- **`backend_install.lua`** — Ensures Homebrew and local tap exist, runs `brew extract` to pin the version, installs without linking, copies keg to mise's install path. Handles version mismatches (e.g., extract `1.7` installs as `1.7.1`).
- **`backend_exec_env.lua`** — Adds `<install_path>/bin` to PATH.

`metadata.lua` declares plugin identity. `mise-tasks/test` is a bash integration test.

## Lua Environment

Mise provides built-in modules (`http`, `json`, `cmd`, `file`) — these are globals, not LuaRocks packages. The `.luarc.json` configures the LSP to recognize them. Runtime is Lua 5.1 (mise's embedded Luau), despite `lua = "5.4"` in mise.toml being the dev tool version.

## Key Design Decisions

- `brew extract` and `brew install` failures are caught with `pcall` because both commands exit non-zero in expected scenarios (GitHub API warnings, link conflicts with other versions)
- The plugin only supports `homebrew/core` formulae
- `MISE_USE_VERSIONS_HOST = "0"` is set in mise.toml to disable mise's versions host, forcing the plugin's own version resolution
