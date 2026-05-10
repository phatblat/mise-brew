PLUGIN = {
    name = "brew",
    version = "0.1.0",
    description = "Homebrew backend for mise with version pinning via local tap",
    author = "phatblat",
    homepage = "https://github.com/phatblat/mise-brew",
    license = "Apache-2.0",
    notes = {
        "Requires Homebrew to be installed",
        "Uses a local tap for version extraction from homebrew/core history",
        "Supports concurrent version installs via brew extract",
    },
}
