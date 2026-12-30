local Look = require("games.linden.character.look")
local Roles = require("games.linden.editor.roles")
local Stature = require("games.linden.character.stature")
local Studio = require("tests.studio")
local Torso = require("games.linden.character.torso")

-- Exercise complete presets, including combinations split between different garment packs.
local function fitting(model, player, cut, body, angle, broad)
    local id = Roles.groups[3].ids[cut]
    local profile = model(id, body)
    if broad then
        for _, field in ipairs(Torso.fields) do profile[field[1]] = field[2] end
        profile.build, profile.fitness, profile.height = 9, 7, 9
    end
    local look = Roles.fit(profile, id)
    -- The tailor leaves out masks and jewellery. The veil below them still has to fit.
    for key, value in pairs(Roles[id][2]) do look[key] = value end
    player.id, player.yaw, player.state.look = 1, angle, Look.encode(look)
    local saved = Look.decode(player.state.look)
    for key, value in pairs(Roles[id][2]) do assert(saved[key] == value, key) end
    return saved
end

-- Inspect the veil at the collar and both temples with the actual frames under the headgear.
local function portrait(renderer, model, name, cuts, angle, broad)
    Studio.sheet(renderer, name, 3, 2, function(player, i)
        local column, body = (i - 1) % 3 + 1, i <= 3 and 1 or 2
        local look = fitting(model, player, cuts[column], body, angle[column], broad)
        local distance, target = Studio.portrait(player, look, 2)
        return distance, target + (look.mask == 19 and -0.07 or 0.045), 0
    end)
end

local function seated(renderer, model, name, cuts, broad)
    Studio.sheet(renderer, name, 3, 2, function(player, i)
        local column, body = (i - 1) % 3 + 1, i <= 3 and 1 or 2
        local look = fitting(model, player, cuts[column], body, ({-0.18, 0.79, 1.26})[column], broad)
        local scale = Stature.scale(body, look.height)
        local target = (body == 1 and 1.11 or 1.02) * scale - Stature.seatDrop(body, scale)
        player.state.sitting, player.center = true, -0.22 * math.sin(player.yaw)
        return 3.74 * scale, target, 4
    end)
end

-- Look up and down at a nearby speaker on either side, with the collar following only the torso.
local function turn(renderer, model)
    local floor = {height = function() return 0 end, trace = function() return 1 end}
    Studio.sheet(renderer, "revier-blick", 3, 2, function(player, i)
        local column, body = (i - 1) % 3 + 1, i <= 3 and 1 or 2
        local angle = ({-1.68, 2.67, -2.96})[column]
        local look = fitting(model, player, 4, body, angle, column ~= 1)
        local facing = angle + (column == 3 and -1.1 or 1.1)
        local distance, target = Studio.portrait(player, look, 2)
        player.lead, player.world = 20, floor
        player.actors = {{id = 2, x = -math.sin(facing), z = -math.cos(facing), state = {},
                          eyeY = column == 2 and 2.23 or 0.79, level = 1}}
        return distance, target - 0.07, 0
    end)
end

-- Check a one-handed screen, two-handed tablet and an active call on each rig.
local function devices(renderer, model)
    Studio.sheet(renderer, "revier-geraete", 3, 2, function(player, i)
        local device, body = (i - 1) % 3 + 1, i <= 3 and 1 or 2
        local look = fitting(model, player, 7, body, ({-0.90, 0.62, -1.29})[device])
        local scale = Stature.scale(body, look.height)
        player.lead, player.state.device = 30, device
        player.center = -0.10 * math.sin(player.yaw)
        return 4.26 * scale, (body == 1 and 1.37 or 1.26) * scale, 4
    end)
end

return function(renderer, model)
    devices(renderer, model)
    turn(renderer, model)
    portrait(renderer, model, "revier-schleier", {4, 4, 4}, {0.15, 1.22, 2.92})
    portrait(renderer, model, "revier-nacken", {4, 4, 4}, {1.67, -2.69, -1.03}, true)
    portrait(renderer, model, "revier-brille", {3, 6, 12}, {1.19, -0.88, 0.38})
    portrait(renderer, model, "revier-weit", {4, 6, 9}, {1.54, 1.38, -1.32}, true)
    seated(renderer, model, "revier-sitz", {3, 6, 7})
    seated(renderer, model, "revier-boxen", {7, 7, 7}, true)
    seated(renderer, model, "revier-saume", {5, 9, 11})
end
