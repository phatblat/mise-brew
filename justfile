# mise-brew — Homebrew backend for mise

set export
set ignore-comments
set script-interpreter := ['bash', '-eu']
set quiet
set unstable

#
# aliases
#

alias fmt := format
alias i := install
alias ls := list
alias t := test

[script]
_default:
    just --list

#
# development recipes
#

# List installed tool versions
[group('info')]
list:
    mise list --local

# Link plugin locally for development
[group('development')]
link:
    mise plugin link --force brew .

# List remote versions for a tool
[group('development')]
ls-remote tool="jq":
    mise ls-remote brew:{{ tool }}

# Install tools from mise.toml
[group('configuration')]
install:
    mise install

# Run a tool version
[group('development')]
exec tool="jq" version="1.7.1" *args="--version":
    mise exec brew:{{ tool }}@{{ version }} -- {{ tool }} {{ args }}

# Uninstall a tool version
[group('development')]
uninstall tool="jq" version="1.7.1":
    mise uninstall brew:{{ tool }}@{{ version }}

#
# checks recipes
#

# Check Lua formatting without modifying
[group('checks')]
format-check:
    stylua --check metadata.lua hooks/

# Run the test suite
[group('checks')]
test:
    mise-tasks/test

#
# configuration recipes
#

# Format Lua source files
[group('configuration')]
format:
    stylua metadata.lua hooks/
    just --fmt

#
# tap recipes
#

# Show extracted formulae in the local tap
[group('tap')]
[script]
tap-list:
    tap_path="$(brew --repository mise-brew/versions)/Formula/"
    if [ -d "$tap_path" ]; then
        ls "$tap_path"
    else
        echo "No tap created yet"
    fi

# Clean up the local tap
[group('tap')]
tap-clean:
    brew untap mise-brew/versions 2>/dev/null || true
