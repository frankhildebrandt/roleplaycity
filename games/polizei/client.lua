-- Illuminate the same hanging lamps that the demo places, including rotated groups.
local base = require("games.linden.client")
local game = require("games.polizei")
local Doors = require("games.linden.placements.polizei.tueren")
local Levels = require("games.polizei.levels")
local scenery = setmetatable({}, {__index = base.scenery})
local lamps = {}
local pause = {name = "Pause", range = 0}

for _, item in ipairs(game.layout.objects.all) do
    if item.shape.id == "polizei_deckenlicht" or item.shape.id == "polizei_zellenlicht" then
        lamps[#lamps + 1] = item
    end
end

function scenery.lights(renderer, cell, player)
    base.scenery.lights(renderer, cell, player)
    local objects = game.layout.objects
    local height = objects.height(player.x, player.z)
        + Levels.rise(objects, player.state and player.state.floor or 0, player.x, player.z)
    for _, lamp in ipairs(lamps) do
        local dy = lamp.y - height - 2.9
        local distance = (lamp.x - player.x)^2 + (lamp.z - player.z)^2 + 5*dy^2
        if lamp.shape.id == "polizei_zellenlicht" and distance < 5.2^2 then
            renderer:light(lamp.x, lamp.y - 0.10, lamp.z, 4.12, 0xffe6bc, 0.38)
        elseif lamp.shape.id == "polizei_deckenlicht" and distance < 7^2 then
            renderer:light(lamp.x, lamp.y - 0.12, lamp.z, 4.85, 0xffd69f, 0.475)
        end
    end
end

local function view(client)
    Doors.display(client.world)
    local data = base.view(client)
    client.camera.onBreak = data.me and not client.session:line() and Levels.onBreak(client.world, data.me)
    if client.camera.onBreak then data.mode = pause end
    return data
end

local function controls(camera, dt, dispatch)
    local x, z, run, talk = base.controls(camera, dt, dispatch)
    return x, z, run, talk and not camera.onBreak
end

local function avatar(id)
    local model = base.avatar.new(id)
    function model:animate(player, time, actors, world)
        local floor = Levels.view(world, player.state.floor)
        base.avatar.animate(self, player, time, Levels.peers(player, actors), floor)
    end
    return model
end

local function viewpoint(camera, player, model)
    local motion = base.viewpoint(camera, player, model)
    camera.height = motion.eyeY + motion.ground - game.layout.terrain.height(motion.x, motion.z)
    return motion
end

return setmetatable({scenery = scenery, view = view, controls = controls, viewpoint = viewpoint, avatar = {new = avatar}},
                    {__index = base})
