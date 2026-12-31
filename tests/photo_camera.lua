local Camera = require("games.linden.photos.camera")
local View = require("engine.client.mirror_view")
local World = require("engine.world")
local player = {x=0, z=0, ground=0}
local motion = {ground=0, eyeY=1.6}
local source = {eye={x=0, y=1.6, z=0}, target={x=0, y=1.6, z=-1}}
local world = setmetatable({open={}, grid={}, terrain={height=function() return 0 end}}, World)
local cell = {solids={}}
function world.grid:visit(_, _, _, _, visit) return visit(cell) end

local function fly(camera, x, y, z, unrestricted)
    camera.move = {x=x, y=y, z=z}
    camera:place(world, player, unrestricted, motion)
    return camera.eye
end

local camera = Camera.new(source, 58)
local p = fly(camera, 60, 80, 0)
assert(math.abs(p.x-6)<1e-6 and math.abs(p.y-9.6)<1e-6)
local wall = {id=1, x=2, z=0, w=0.1, d=3, h=4}
cell.solids = {wall}
camera = Camera.new(source, 58)
p = fly(camera, 9, 0, 0)
assert(p.x>1.7 and p.x<1.79)
camera.fov = 100
p = fly(camera, 0, 0, 0)
assert(p.x<1.64)
world.open[1] = true
assert(fly(camera, 5, 0, 0).x>6)
world.open[1] = nil
assert(fly(camera, 0, 0, 0).x<1.64)
assert(fly(camera, 25, 0, 0, true).x>25)
assert(fly(camera, 0, 0, 0).x<1.64)

-- A sideways move across a thin partition is blocked even if the destination sees the head.
cell.solids = {{id=2, x=0, z=-4, w=0.05, d=1, h=4}}
camera = Camera.new(source, 58)
assert(fly(camera, -2, 0, -4).x == -2)
assert(fly(camera, 4, 0, 0).x < -0.15)
cell.solids = {{id=3, x=0, z=0, y=2.8, w=8, d=8, h=0.1}}
camera = Camera.new(source, 58)
assert(fly(camera, 0, 20, 0).y < 2.65)
assert(fly(camera, 0, -20, 0).y >= 0.16-1e-6)
world.terrain.bed = function() return -6 end
assert(fly(camera, 0, -20, 0).y < -5.7 and camera.submerged)
assert(fly(camera, 0, -20, 0, true).y < -25)
assert(source.eye.x==0 and source.eye.y==1.6 and source.eye.z==0)

camera.pitch, camera.roll = math.rad(65), math.pi/2
camera:aim()
local lens = View.lens(camera, camera.fov, 16/9)
assert(math.abs(lens.up[1]-1)<1e-6 and lens.right[2]<0)
assert(math.abs(lens.ahead[2]+math.sin(camera.pitch))<1e-6)
return true
