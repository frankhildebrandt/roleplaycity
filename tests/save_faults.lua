local Game = require("games.linden")
local Save = require("games.linden.character.save")
local Simulation = require("engine.simulation")
local memory = require("engine.profiles").temporary

local function registered(player)
    player.created, player.characterName, player.characterAge = true, "Jule Weiß-Müller", 32
    return player
end

-- Run an action and return what the server wrote to its log meanwhile.
local function logged(action)
    local lines, stderr = {}, io.stderr
    io.stderr = {write = function(_, text) lines[#lines + 1] = text end}
    local ok, err = pcall(action)
    io.stderr = stderr
    assert(ok, err)
    return table.concat(lines)
end

-- A place nobody can come back to costs the way since the last checkpoint and no money, whether the server notices it at a
-- checkpoint, at a purchase or when the player leaves.
local function misplaced()
    local store = memory(4)
    local sim = Simulation.new(Game, store)
    local player = registered(assert(sim:join(1, "Jule")))
    assert(sim.profiles:save(player))
    local x, z, yaw = player.x, player.z, player.yaw
    for _, field in ipairs({"yaw", "x"}) do
        player.economy.cash = player.economy.cash + 700
        player[field] = field == "x" and math.huge or 9.42
        local cash = player.economy.cash
        local log = logged(function() sim:leave(1) end):gsub("Money without a source: 700 cents\n", "")
        player = assert(sim:join(1, "Jule"))
        assert(player.economy.cash == cash, "Money is lost with the place")
        assert(player.x == x and player.z == z and player.yaw == yaw)
        assert(log == "Kept a part of the last character profile: place " .. field .. "\n", log)
    end
end

-- Somebody on a seat with an unusable heading stands up next to it. Somebody unconscious stays unconscious.
local function fallback()
    local player = registered(Game.spawn(1, "Jule"))
    player.state.sitting, player.standing = true, {x = 3, z = 4, yaw = 1}
    local seated = assert(Save.encode(player))
    player.yaw = 9.42
    local data, reason = Save.encode(player, seated)
    assert(reason == "place yaw" and data:find("\n3 4 1\n-\n", 1, true))
    player.state.sitting, player.state.ragdoll, player.economy.rest = false, true, 20
    local back = Game.spawn(2, "Jule")
    local sim = Simulation.new(Game)
    assert(Save.restore(sim.world, back, {}, assert((Save.encode(player, seated))), Game.radius))
    assert(back.economy.rest == 20 and back.x == 3 and back.z == 4)
    assert(not Save.encode(player))
end

-- The operator reads which field is at fault and never what it contains or whose it is.
local function reasons()
    local cases = {
        ["look"] = function(p) p.state.look = "private" end,
        ["registration"] = function(p) p.characterAge = nil end,
        ["sitting style"] = function(p) p.state.legPose = 99 end,
        ["tattoos"] = function(p) p.ink = "private" end,
        ["economy cash"] = function(p) p.economy.cash = -5 end,
        ["economy hunger"] = function(p) p.economy.hunger = 1.5 end,
        ["economy effect"] = function(p) p.economy.effect = "private" end,
    }
    for reason, spoil in pairs(cases) do
        local sim = Simulation.new(Game, memory(4))
        local player = registered(assert(sim:join(1, "Jule")))
        spoil(player)
        local log = logged(function() assert(not sim.profiles:save(player)) end)
        assert(log == "Could not save character profile: " .. reason .. "\n", log)
    end
end

misplaced()
fallback()
reasons()
