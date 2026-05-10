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
        -- brew extract may exit non-zero due to GitHub API warnings on local taps,
        -- even when extraction succeeds. Verify by checking the formula file.
        pcall(function()
            cmd.exec("brew extract --version=" .. version .. " " .. tool .. " " .. TAP_NAME)
        end)
        if not formula_extracted(tool, version) then
            error("Failed to extract " .. tool .. "@" .. version .. " from homebrew/core")
        end
    end

    -- brew install may exit non-zero due to link conflicts with other versions.
    -- This is expected — we don't want linking, mise manages PATH instead.
    pcall(function()
        cmd.exec("brew install " .. formula)
    end)

    -- Discover the actual keg path — the installed version may differ from
    -- the extract version (e.g., extract 1.7 installs as 1.7.1)
    local formula_cellar = cmd.exec("brew --cellar " .. tool .. "@" .. version):gsub("%s+$", "")
    if not file.exists(formula_cellar) then
        error("brew install failed for " .. formula)
    end
    local keg_version = cmd.exec("ls " .. formula_cellar):gsub("%s+$", "")
    local keg_path = formula_cellar .. "/" .. keg_version

    cmd.exec("cp -R " .. keg_path .. "/. " .. install_path)

    return {}
end
