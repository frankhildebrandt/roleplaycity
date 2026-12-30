-- Exercise Tidenbruch in the regular picker and through authoritative character requests.
local Atlas = require("games.linden.island.atlas")
local Game = require("games.linden")
local Look = require("games.linden.character.look")
local Ownership = require("games.linden.character.ownership")
local Picker = require("games.linden.editor.wardrobe_picker")
local Simulation = require("engine.simulation")
local Style = require("games.linden.editor.style")

local previous = "C002077VVVVVVOOOOOJ0000000000-00000000000000000K300000c100000000000000000000000000000000003"
local first = {top = 55, coat = 104, vest = 8}
local last = {top = 62, coat = 110, vest = 10}

-- Select through the same family row as the shop, starting from the previously worn layers.
local function fitting(look, slot, id, owned)
    for _, section in ipairs(Style) do
        if section[1][1] == slot then
            local picker = Picker.new(look, section[1], section.view, owned)
            picker:arrange("brands")
            for family, group in ipairs(picker.groups) do
                if (group.brand or group.name) == "Tidenbruch" then
                    for index, value in ipairs(group.ids) do
                        if value == id then
                            picker:filter(family)
                            picker:choose(index)
                            assert(picker:chosen() == id)
                            return Look.encode(picker.draft)
                        end
                    end
                end
            end
        end
    end
end

-- No money changes hands under the current shop rules. Ownership must survive a profile reload.
local function shop(body)
    local sim = Simulation.new(Game)
    local player = assert(sim:join(1, "Local"))
    local saved = Look.decode(previous)
    saved.body = body
    local start = Look.encode(saved)
    assert(Game.characters.request(sim, player, "start 29 " .. start .. " Mika West") == "saved")
    player = sim.players[1]
    local x, z = player.x, player.z
    local store = Atlas.targets.wind.origin
    local angle = math.rad(store.yaw)
    local cash, bank = player.economy.cash, player.economy.bank
    local function request(code)
        sim.tick = sim.tick + 5
        return Game.characters.request(sim, player, "ch:" .. code)
    end
    for _, slot in ipairs({"vest", "top", "coat"}) do
        for id = first[slot], last[slot] do
            local owned = player.wardrobe
            assert(Ownership.has(owned, slot, first[slot] - 1) and not Ownership.has(owned, slot, id))
            assert(not fitting(saved, slot, id, owned))
            local trial = assert(fitting(saved, slot, id))
            assert(request(trial) == "denied" and player.state.look == start and player.wardrobe == owned)
            player.x, player.z = store.x - 3 * math.sin(angle), store.z - 3 * math.cos(angle)
            assert(request(trial) == "saved" and Ownership.has(player.wardrobe, slot, id))
            assert(player.economy.cash == cash and player.economy.bank == bank)
            player.x, player.z = x, z
            assert(request(start) == "saved" and fitting(saved, slot, id, player.wardrobe) == trial)
            assert(request(trial) == "saved" and request(start) == "saved")
        end
    end
    local restored = Game.spawn(2, "Local")
    assert(Game.profile.restore(sim.world, restored, {}, assert(Game.profile.encode(player)), Game.radius))
    assert(restored.state.look == start and restored.wardrobe == player.wardrobe)
    for slot, from in pairs(first) do
        for id = from - 1, last[slot] do assert(Ownership.has(restored.wardrobe, slot, id)) end
    end
end

return function()
    local saved = Look.decode(previous)
    assert(saved.top == 54 and saved.coat == 103 and saved.vest == 7 and Look.encode(saved) == previous)
    for slot, to in pairs(last) do assert(Look.limits[slot] >= to) end
    for body = 1, 2 do shop(body) end
end
