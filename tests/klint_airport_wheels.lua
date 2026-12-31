-- Use the existing geometry-stamp-test from a scratch directory linking engine, games, assets and packages.
-- Link this file there as tests/geometry_stamp.lua. Run each case in a fresh process with
-- geometry-stamp-test benchmark followed by tile, plain-tile, train or plain-train.
require("jit.opt").start("maxtrace=16384", "maxmcode=16384", "hotloop=200", "hotexit=64", "maxside=40")
package.path = "./?.lua;./?/init.lua"
local world = require("engine.world").new(require("games.linden.layout"))
local Frame = require("games.linden.scenery.city.frame")
local Scenery = require("games.linden.scenery")
local cell = world.grid:at(110,13120)
assert(cell.id==805139 and cell.x==96 and cell.z==13104)
for _,x in ipairs({104.3,105.6,109.7,108}) do assert(world.grid:at(x,13120)==cell) end
local train
for _,p in ipairs(cell.airfield) do
    if p.x==110 and p.z==13120 then train = p end
end
assert(train and train.yaw==math.rad(-9))

local function drawTrain(level)
    local g = Geometry.new()
    train.draw(Frame.new(g,cell,train,level))
    return g
end
local function drawTile(level) return Scenery.tile(cell,level) end

-- Keep the actual cell builder and stop before its GPU upload.
local stamp,upload,uploads = Geometry.stamp,Geometry.upload,0
function Geometry:upload() uploads = uploads+1 end
local mode = benchmark or "tile"
local name = mode:gsub("^plain%-","")
assert(name=="tile" or name=="train")
local draw = name=="tile" and drawTile or drawTrain
Geometry.stamp = name==mode and stamp or false
print("mode,sample,triangles,capacity_bytes,cpu_ms,wall_ms")
for i=0,24 do
    if i%4==0 then collectgarbage("collect") end
    collectgarbage("stop")
    local wall,cpu = now(),os.clock()
    local g = draw(0)
    local elapsed,real = (os.clock()-cpu)*1000,(now()-wall)*1000
    collectgarbage("restart")
    print(("%s,%d,%d,%d,%.3f,%.3f"):format(mode,i,g:triangles(),storage(g),elapsed,real))
end

-- A wheel profile belongs to this build alone. Observe its lifetime without keeping it alive.
local seen = setmetatable({},{__mode="k"})
local calls,forms,bytes = 0,0,0
local function place(g,source,...)
    if not seen[source] then
        assert(source:bytes()==0)
        forms,bytes = forms+1,bytes+storage(source)
        seen[source] = true
    end
    calls = calls+1
    stamp(g,source,...)
end
local function check(build,level)
    local start = uploads
    Geometry.stamp = false
    local before = build(level)
    Geometry.stamp = build==drawTrain and place or stamp
    local after = build(level)
    assert(uploads-start==(build==drawTile and 2 or 0))
    local d,n = compare(before,after)
    print(("%s L%d | %d triangles | position %.9g m, normal %.9g"):format(
        build==drawTrain and "train" or "tile",level,after:triangles(),d,n))
end
local copies = {[0]=12,4,12,0}
local sources = {[0]=2,1,2,0}
for level=0,3 do
    calls,forms,bytes = 0,0,0
    if level<3 then check(drawTile,level) end
    check(drawTrain,level)
    assert(calls==copies[level] and forms==sources[level])
    print(("%d copies from %d sources, %d temporary bytes"):format(calls,forms,bytes))
end
Geometry.stamp,Geometry.upload = stamp,upload
collectgarbage("collect")
collectgarbage("collect")
assert(not next(seen))
print("PASS airport wheels | no retained sources")
