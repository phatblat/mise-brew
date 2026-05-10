local cmd = require("cmd")
local file = require("file")

local TAP_NAME = "mise-brew/versions"

local function ensure_brew()
    local ok, _ = pcall(function()
        cmd.exec("brew --version")
    end)
    if not ok then
        error("Homebrew is not installed. Install from https://brew.sh")
    end
end

local function ensure_tap()
    local taps = cmd.exec("brew tap")
    if not taps:find(TAP_NAME, 1, true) then
        cmd.exec("brew tap-new " .. TAP_NAME)
    end
end

local function formula_extracted(tool, version)
    local tap_path = cmd.exec("brew --repository " .. TAP_NAME):gsub("%s+$", "")
    local formula_file = tap_path .. "/Formula/" .. tool .. "@" .. version .. ".rb"
    return file.exists(formula_file)
end

function PLUGIN:BackendInstall(ctx)
    local tool = ctx.tool
    local version = ctx.version
    local install_path = ctx.install_path

    ensure_brew()
    ensure_tap()

    local formula = TAP_NAME .. "/" .. tool .. "@" .. version

    if not formula_extracted(tool, version) then
        cmd.exec("brew extract --version=" .. version .. " " .. tool .. " " .. TAP_NAME)
    end

    cmd.exec("brew install " .. formula)

    -- Copy keg contents to mise's install path so mise manages the PATH
    local cellar = cmd.exec("brew --cellar"):gsub("%s+$", "")
    local keg_path = cellar .. "/" .. tool .. "@" .. version .. "/" .. version
    cmd.exec("cp -R " .. keg_path .. "/. " .. install_path)

    return {}
end
