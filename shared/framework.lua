local config = require 'shared.config'

local CORES = {
    { 'esx', 'es_extended' },
    { 'qbox', 'qbx_core' }, -- before qb-core, which Qbox also answers to
    { 'qbcore', 'qb-core' },
}

---@return 'esx' | 'qbcore' | 'qbox' | 'standalone'
local function detect()
    if config.framework ~= 'auto' then return config.framework end

    for i = 1, #CORES do
        if GetResourceState(CORES[i][2]) == 'started' then return CORES[i][1] end
    end

    for i = 1, #CORES do
        local core = CORES[i][2]

        if IsDuplicityVersion() and GetResourceState(core) ~= 'missing' then
            lib.print.warn(('%s is not running yet, so the HUD starts without a framework. Start SY_Hud after it.'):format(core))
        end
    end

    return 'standalone'
end

return detect()
