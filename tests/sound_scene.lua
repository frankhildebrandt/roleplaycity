local Game = require("games.linden")
local Simulation = require("engine.simulation")
local Figure = require("tests.animation_figure")
local Sound = require("games.linden.sound")
local Hud = require("games.linden.hud")
local Options = require("games.linden.settings.options")
local sole = require("games.linden.character.animation.soles")
local Levels = require("games.linden.levels")

-- A real island grid and walking skeleton. Only the device and network inputs are substituted.
return function(mixer, body, cut)
    local world = Simulation.new(Game).world
    world.environment = {seconds = 200, stamp = 200, weather = {0.25, 0, 0.02, 0}}
    body = body or 2
    local figure = Figure.new(body, {walk = 1}, world, 5, cut and sole(body, cut))
    figure.look = {shoeCut = cut or 1, shoes = 1}
    figure.motion.flex = 0
    local player = figure.player
    local client = {world = world, actors = {visible = {[1] = player}}, scene = {avatars = {[1] = figure}},
                    session = {inbox = {}}, hud = Hud.new(), editor = {}, camera = {yaw = 0}}
    local sound = Sound.new(mixer)
    sound:configure(Options.read())
    local function step(dt)
        figure.terrain = Levels.view(world, player.state.floor)
        figure:step(dt)
        figure.motion.ground = figure.ground
        world.environment.seconds = world.environment.seconds + dt
        sound:update(client, player, figure.time)
    end
    return sound, client, figure, step
end
