local Simulation = require("engine.simulation")
local Scene = require("engine.client.scene")
local Local = require("engine.packages.local_source")
local Program = require("games.linden.labor.program")

-- Only trusted map sources from the running checkout participate in a solo reload.
local function unload()
    local saved = {}
    for key, value in pairs(package.loaded) do
        if key == "games.linden" or key:match("^games%.linden%.") or key:match("^assets%.objects%.") then
            saved[key] = value
        end
    end
    for key in pairs(saved) do package.loaded[key] = nil end
    return saved
end

-- Build the new collision grid and visible tiles before replacing the running simulation.
local function prepare(ui)
    local game = require("games.linden")
    local style = require("games.linden.client")
    local sim = Simulation.new(game)
    local me = assert(sim:join(1, ui.me.name))
    local solo = require("games.linden.labor.solo")
    me.x, me.z, me.yaw = ui.me.x, ui.me.z, ui.me.yaw
    assert(not sim.world:blocked(me.x, me.z, game.radius), "Neue Karte blockiert deinen Standort")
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
    if ui.admin and ui.admin.menu then return nil, "Adminmenü schließen" end
    local car = ui.me.rental
    local parked = car and state.car==car.id and car.driver==ui.me.id and car.speed==0
    if ui.photos.mode or ui.photos.shot or ui.me.speed ~= 0 or state.floor ~= 0
        or ((state.sitting or state.car) and not parked) or state.carry or state.lift or state.depth or state.bed or state.climb or state.ragdoll then
        return nil, "Zum Neuladen auf ebenem Boden stehen bleiben und den Fotomodus schließen"
    end
    local saved = unload()
    local ok, nextMap = pcall(prepare, ui)
    if not ok then
        unload()
        for key, value in pairs(saved) do package.loaded[key] = value end
        return nil, tostring(nextMap):sub(1, 512)
    end
    ui.sim, ui.scene, ui.me = nextMap.sim, nextMap.scene, nextMap.me
    ui.world, ui.session.players = ui.sim.world, ui.sim.players
    setmetatable(ui,nextMap.solo)
    if ui.id == "ironhook" then ui.admin = require("games.linden.labor.admin").new(ui) end
    ui.actors.snap = ui.scene.style.snap
    ui.packs.labor.generation = ui.packs.labor.generation + 1
    return "Lua-Karte und 3D-Modelle neu geladen · nur im Solo-Labor"
end
