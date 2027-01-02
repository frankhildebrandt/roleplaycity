local Simulation = require("engine.simulation")
local Local = require("engine.packages.local_source")
local Program = require("games.linden.labor.program")

local client = {["engine.client.scene"]=true, ["engine.client.camera"]=true, ["engine.client.glide"]=true,
    ["engine.client.feeler"]=true, ["engine.client.slip"]=true}

-- Only trusted map sources from the running checkout participate in a solo reload.
local function unload()
    local saved = {}
    for key, value in pairs(package.loaded) do
        if client[key] or key == "games.linden"
            or key:match("^games%.linden%.") or key:match("^assets%.objects%.") then
            saved[key] = value
        end
    end
    for key in pairs(saved) do package.loaded[key] = nil end
    return saved
end

-- Keep the exact seat and exit or reject the new map, even if a nearby fallback is free.
local function restore(world, me, old, radius, height)
    if not height then
        me.x, me.z, me.yaw = old.x, old.z, old.yaw
        assert(not world:blocked(me.x, me.z, radius), "Neue Karte blockiert deinen Standort")
        return
    end
    local floor = old.state.floor
    local place = require("games.linden.character.position")
    local levels = require("games.linden.levels")
    local exit = old.state.sitting and old.standing or nil
    assert(place(world, me, {}, floor, old, exit, radius)
        and me.state.floor == floor and me.x == old.x and me.z == old.z
        and math.abs(levels.view(world, floor):height(me.x, me.z) - height) < 0.01,
        "Die neue Karte verändert deinen Standort")
    if exit then
        assert(me.seatObject and me.seatObject.shape.id == old.seatObject.shape.id
            and me.standing.x == exit.x and me.standing.z == exit.z,
            "Sitzplatz oder Ausstieg geändert. Bitte zuerst aufstehen")
    end
    me.yaw = old.yaw
end

-- Build the new collision grid and visible tiles before replacing the running simulation.
local function prepare(ui, height)
    local Scene = require("engine.client.scene")
    local game = require("games.linden")
    local style = require("games.linden.client")
    local sim = Simulation.new(game)
    local me = assert(sim:join(1, ui.me.name))
    local solo = require("games.linden.labor.solo")
    me.state.look = ui.me.state.look
    restore(sim.world, me, ui.me, game.radius, height)
    require("games.linden.labor.rental")(ui,sim,me)
    sim.world.occupants:update(me)
    sim.interest:update(me)
    sim.world.environment = ui.world.environment
    local scene = Scene.new(sim.world, style, ui.fonts)
    scene:configure(ui.scene.graphics)
    Geometry.clearPlants()
    scene:update(me, {}, ui.time, true)
    for _, item in ipairs(scene.objects.nearby) do scene.objects:asset(item.shape) end
    local lab = ui.packs.labor
    if lab.program then
        local frame, err = Local.try(Program.evaluate, lab.program, sim.world, me, lab.models, 0, "map")
        assert(frame, err)
        lab.frame = frame
    end
    return {sim=sim, scene=scene, me=me, solo=solo}
end

return function(ui)
    local state = ui.me.state
    if (ui.admin or ui).menu then return nil, "Bitte zuerst das Menü schließen" end
    local car = ui.me.rental
    local parked = car and state.car==car.id and car.driver==ui.me.id and car.speed==0
    local seated = state.sitting and not state.car and ui.me.standing and ui.me.seatObject
    if ui.photos.mode or ui.photos.shot or ui.me.speed ~= 0 or ui.me.flight
        or (state.car and (not parked or state.floor ~= 0)) or (state.sitting and not parked and not seated)
        or state.carry or state.lift or state.depth or state.bed or state.climb or state.ragdoll then
        return nil, "Zum Neuladen auf ebenem Boden stehen bleiben und den Fotomodus schließen"
    end
    local height
    if seated or state.floor ~= 0 then
        height = require("games.linden.levels").view(ui.world, state.floor):height(ui.me.x, ui.me.z)
    end
    local saved = unload()
    local ok, nextMap = pcall(prepare, ui, height)
    if not ok then
        unload()
        for key, value in pairs(saved) do package.loaded[key] = value end
        return nil, tostring(nextMap):sub(1, 512)
    end
    ui.sim, ui.scene, ui.me = nextMap.sim, nextMap.scene, nextMap.me
    ui.world, ui.session.players = ui.sim.world, ui.sim.players
    setmetatable(ui,nextMap.solo)
    setmetatable(ui.camera,require("engine.client.camera"))
    if ui.id == "ironhook" then ui.admin = require("games.linden.labor.admin").new(ui) end
    require("games.linden.labor.panels").attach(ui)
    ui.actors.snap = ui.scene.style.snap
    ui.packs.labor.generation = ui.packs.labor.generation + 1
    return "Lua-Karte und 3D-Modelle neu geladen · nur im Solo-Labor"
end
