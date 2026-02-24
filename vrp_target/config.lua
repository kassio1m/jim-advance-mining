Config = {}

Config.ESX = false


Config.NonEsxJob = function()
    local PlayerJob = {}
    PlayerJob.name = vRP.getUserFaction{vRP.getUserId{source}}
    return PlayerJob
end
