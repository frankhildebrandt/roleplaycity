-- Link engine, games, assets and packages into a scratch directory. Link this
-- file there as tests/geometry_stamp.lua and run the existing geometry-stamp-test.
package.path = "./?.lua;./?/init.lua"
local grid = require("engine.world").new(require("games.linden.layout")).grid
local Scenery = require("games.linden.scenery")
local Frame = require("games.linden.scenery.city.frame")
local kinds = {fuel=true,fire=true,cold=true,cargo=true}
local cells,trucks = {},{}
local stamp,upload,uploads = Geometry.stamp,Geometry.upload,0
function Geometry:upload() uploads = uploads+1 end

-- Switch only the trucks. Leave every other model in the tile on its usual path.
local method
for _,x in ipairs({-336,-288,-240,-192,-144,192}) do
    local cell = grid:at(x,13104)
    cells[#cells+1] = cell
    for _,p in ipairs(cell.airfield) do
        if kinds[p.args[1]] then
            local draw = p.draw
            trucks[p] = draw
            p.draw = function(...)
                Geometry.stamp = method
                draw(...)
                Geometry.stamp = stamp
            end
        end
    end
end

local seen = setmetatable({}, {__mode="k"})
local calls,forms,bytes
local function place(g,source,...)
    if not seen[source] then
        assert(source:bytes()==0,"A fleet template was uploaded")
        forms,bytes = forms+1,bytes+storage(source)
        seen[source] = true
    end
    calls = calls+1
    stamp(g,source,...)
end

-- Hold the destination meshes through collection. Only the sources should go.
local tiles = {}
local copies,shapes = {[0]=7,0,6},{[0]=3,0,2}
collectgarbage("stop")
for level=0,2 do
    calls,forms,bytes = 0,0,0
    local dp,dn = 0,0
    for _,cell in ipairs(cells) do
        method = false
        local before = Scenery.tile(cell,level)
        method = place
        local after = Scenery.tile(cell,level)
        local d,n = compare(before,after)
        dp,dn = math.max(dp,d),math.max(dn,n)
        tiles[#tiles+1] = after
    end
    assert(calls==11*copies[level] and forms==shapes[level],
        ("Unexpected reuse at L%d with %d copies and %d shapes"):format(level,calls,forms))
    assert(level~=1 or dp==0 and dn==0,"The nine-sided treads must keep their original normals")
    print(("L%d | %d copies, %d sources, %d bytes | position %.9g m, normal %.9g"):format(level,calls,forms,bytes,dp,dn))
end
local horizon,count = Geometry.new(),0
for p,draw in pairs(trucks) do
    p.draw = draw
    draw(Frame.new(horizon,{x=0,z=0},p,3),unpack(p.args))
    count = count+1
end
Geometry.upload = upload
collectgarbage("restart")
collectgarbage("collect")
collectgarbage("collect")
assert(count==11 and horizon:triangles()==0,"Unexpected truck count or visibility")
assert(uploads==2*#tiles,"Expected one upload per tile build")
assert(not next(seen),"A finished tile or the fleet retained a template")
print("PASS airport fleet | no retained sources")
