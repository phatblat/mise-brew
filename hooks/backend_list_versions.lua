local http = require("http")
local json = require("json")

local API_BASE = "https://formulae.brew.sh/api/formula/"

function PLUGIN:BackendListVersions(ctx)
    local tool = ctx.tool
    local resp = http.get({ url = API_BASE .. tool .. ".json" })
    if resp.status_code ~= 200 then
        error("Formula not found: " .. tool)
    end
    local info = json.decode(resp.body)
    local versions = {}

    if info.versioned_formulae then
        for _, vf in ipairs(info.versioned_formulae) do
            local vf_resp = http.get({ url = API_BASE .. vf .. ".json" })
            if vf_resp.status_code == 200 then
                local vf_info = json.decode(vf_resp.body)
                table.insert(versions, vf_info.versions.stable)
            end
        end
    end

    -- Current stable version goes last (newest)
    table.insert(versions, info.versions.stable)

    return { versions = versions }
end
