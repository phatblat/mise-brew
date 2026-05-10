# mise-brew

Homebrew backend for [mise](https://mise.jdx.dev) with version pinning via a local tap.

## How it works

1. Queries the Homebrew formulae API for available versions
2. Uses `brew extract` to pin a specific formula version into a local tap (`mise-brew/versions`)
3. Installs the extracted formula without linking
4. Copies the keg contents to mise's install path for PATH management

This enables concurrent installs of different versions of the same tool, managed by mise.

## Usage

```bash
# Install the plugin
mise plugin install brew https://github.com/phatblat/mise-brew

# Install a tool
mise install brew:jq@1.7.1

# Use in .mise.toml
```

```toml
[tools]
"brew:jq" = "1.7.1"
```

## Requirements

- [Homebrew](https://brew.sh)
- [mise](https://mise.jdx.dev)

## Limitations

- Only supports formulae from `homebrew/core` (covers most common tools)
- Older versions may build from source (no bottles), which can be slow
- Very old formulae may fail to build on newer macOS/Xcode

## Development

```bash
mise install
mise plugin link --force brew .
mise run test
```

## License

Apache 2.0
