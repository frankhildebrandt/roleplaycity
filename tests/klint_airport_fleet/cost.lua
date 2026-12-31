-- CPU time that Lua needs for the real tiles with trucks: luajit tests/klint_airport_fleet/cost.lua
-- Every primitive only adds to a sum. Native geometry, upload and drawing are not part of the figure.
package.path = "./?.lua;./?/init.lua;"..package.path
local Game = require("games.linden")
local Frame = require("games.linden.scenery.city.frame")
local grid = require("engine.world").new(Game.layout).grid
local kinds = {fire=true,fuel=true,cold=true,cargo=true}

local sink = {count=0,calls=0,sum=0}
local function add(count,x)
    sink.count,sink.calls,sink.sum = sink.count+count,sink.calls+1,sink.sum+x
end
function sink:triangle(x) add(1,x) end
function sink:box(x) add(12,x) end
function sink:tube(x,_,_,_,_,_,_,tip,sides) add(sides*(tip>0 and 4 or 2),x) end
function sink:oval(x,_,_,_,_,_,sides) add(2*sides*(math.floor(sides/2)-1),x) end
function sink:joint(x) add(2,x) end
function sink:triangles() return self.count end
function sink:vertexCount() return 3*self.count end
for _,name in ipairs({"smooth","flag","hem","plant","still"}) do sink[name] = function() end end

local tiles = {}
grid:visit(-400,13040,260,13340,function(cell)
    for _,p in ipairs(cell.airfield or {}) do
        if kinds[p.args[1]] then
            tiles[#tiles+1] = cell
            return
        end
    end
end)

local function draw(cell,detail,only)
    for _,p in ipairs(cell.airfield) do
        if not only or kinds[p.args[1]] then p.draw(Frame.new(sink,cell,p,detail),unpack(p.args)) end
    end
end

-- The median of single runs is steady even when other programs use the processor.
local function median(cell,detail,only)
    local times = {}
    for i=1,51 do
        local start = os.clock()
        for _=1,4 do draw(cell,detail,only) end
        times[i] = (os.clock()-start)/4
    end
    table.sort(times)
    return 1000*times[26]
end

for _,cell in ipairs(tiles) do
    for detail=0,2 do
        sink.count,sink.calls = 0,0
        draw(cell,detail,true)
        local count,calls = sink.count,sink.calls
        print(("Tile %d, %d at detail %d: trucks %.3f ms, %d triangles in %d calls, whole tile %.3f ms")
            :format(cell.x,cell.z,detail,median(cell,detail,true),count,calls,median(cell,detail)))
    end
end
