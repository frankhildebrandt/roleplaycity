-- The computers in the buildings of the stations. They open the same apps as the tablet of the job.
local Levels = require("games.linden.levels")
local Stations = require("games.linden.jobs.stations")
local Computers = {reach = 1.5}
local models = {
    polizei_notebook = true, kcpd_laptop = true, klint_laptop = true,
    krankenhaus_bildschirm = true, krankenhaus_bildschirm_en = true, shop_bestellmonitor = true,
}
local known = setmetatable({}, {__mode = "k"})

local function collect(objects)
    local list = {}
    for _, item in ipairs(objects.all) do
        local base = item.shape and models[item.shape.id] and Stations.at(item.x, item.z)
        if base then list[#list + 1] = {x = item.x, y = item.y, z = item.z, base = base} end
    end
    return list
end

-- The station of the computer within reach. It stands on a worktop of the floor the player is on.
function Computers.near(world, player)
    local s = player and player.state
    if not s or player.flight or s.car or s.bed or s.carry or s.lift or s.ragdoll or s.depth then return end
    if not Stations.at(player.x, player.z) then return end
    known[world.objects] = known[world.objects] or collect(world.objects)
    local ground = Levels.view(world, s.floor):height(player.x, player.z)
    for _, item in ipairs(known[world.objects]) do
        local above = item.y - ground
        if above > 0.4 and above < 1.4 and (item.x - player.x)^2 + (item.z - player.z)^2 < Computers.reach^2 then return item.base end
    end
end

return Computers
