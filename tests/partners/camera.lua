local Camera = require("engine.client.camera")
local frame = require("games.linden.partners.camera")
local player = {yaw = 0}
local world = {trace = function() return 1 end}
local m = {x = 0, z = 0.5, ground = 0, eyeY = 1.61, gait = {terrain = world}}
local center = {x = 0, z = 0, ground = 0, weight = 0, start = 1}
local avatar = {motion = m}

-- Without a mutually confirmed pose there is no framing. End a full gesture at the original heading.
local camera = Camera.new()
assert(not frame(camera, player, avatar) and not camera.pair)
avatar.pair = center
assert(frame(camera, player, avatar).z == m.z and camera.yaw == 0)
center.weight = 1
assert(frame(camera, player, avatar).z == 0 and math.sin(camera.yaw) > 0.8)
center.weight = 0
assert(frame(camera, player, avatar).z == m.z and camera.yaw == 0)
center.weight = 1
frame(camera, player, avatar)
camera:look(0.07, 0, 0)
local manual = camera.yaw
center.weight = 0.2
assert(not frame(camera, player, avatar) and camera.yaw == manual)

-- The selected viewing side must be clear. Leave first person and confined interiors alone.
camera = Camera.new()
camera.first, center.weight = true, 1
assert(not frame(camera, player, avatar) and camera.yaw == 0)
camera = Camera.new()
camera.inside = true
assert(not frame(camera, player, avatar) and camera.yaw == 0)
camera = Camera.new()
world.trace = function() return 0.2 end
assert(not frame(camera, player, avatar) and camera.yaw == 0)
camera = Camera.new()
world.trace = function(_, _, eye) return eye.x < 0 and 0.2 or 1 end
assert(frame(camera, player, avatar) and math.sin(camera.yaw) < -0.8)
