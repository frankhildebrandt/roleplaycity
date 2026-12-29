local Hud = require("games.linden.diving.hud")
local Stations = require("games.linden.diving.stations")
local setup = require("tests.sound_scene")
local mixer = {events = {}, loops = {}}
function mixer:load(path) return path end
function mixer:play(name) self.events[#self.events+1] = name end
function mixer:loop(slot, name, gain, _, pitch) self.loops[slot] = {name=name, gain=gain, pitch=pitch} end
function mixer:clear() self.loops = {} end

local sound, client, figure, step = setup(mixer)
local me, motion = figure.player, figure.motion
local rack = Stations[1]
me.x, me.z = rack.site.dive.x, rack.site.dive.z
client.world.environment.weather = {1,1,0,1}
me.state.depth = 0
step(1/60)
local rain = mixer.loops[2].gain
me.state.depth = nil
step(1/60)
me.state.depth, me.state.air, me.speed = 0, 1, 1.55
motion.swimming = {t=0.93}
step(1/60)
motion.swimming.t = 0.01
step(1/60)
assert(#mixer.events == 2 and mixer.events[1]:match("wet") and mixer.events[2]:match("wet"))
me.state.depth, me.state.tank = 2, 0
for i = 1, 60 do step(1/60) end
assert(#mixer.events == 2 and mixer.loops[2].gain < 0.1*rain and mixer.loops[3].pitch < 0.7)
local listener = sound.listener
assert(sound:locate({x=listener.x,z=listener.z,state={depth=0}}, 1.9) == 0)

-- Empty equipment must still be readable. The emergency banner is independent of the normal HUD.
local saved, size, labels = overlay, window.size, {}
overlay = {rect = function() end}
window.size = function() return 800,600 end
local font = {width = function(_, text) return #text*7 end, draw = function(_, text) labels[text] = true end}
local fonts = {body=font, bold=font}
local view = {me=me, world=client.world, players={me}, yaw=0}
Hud.draw(fonts, view)
assert(labels["2,0 m tief"] and labels["Atem"] and labels.Flasche and labels["0 %"])
me.state.air = 0
Hud.warning(fonts, me)
assert(labels["Keine Luft  ·  Notaufstieg"])
me.state.depth, me.x, me.z = nil, rack.x-1.6, rack.z
Hud.draw(fonts, view)
assert(labels["E  ·  Set zurückgeben"])
overlay, window.size = saved, size
