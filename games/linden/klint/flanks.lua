local Collision = require("engine.world.collision")
local Profile = require("games.linden.klint.lanes.profile")
local wall = Profile.wall
local Flanks = {}
-- Probe each facade well behind the corner. Strips run a little way under the wall to close the joint.
local probes = {column=19.5,row=16}
local gap,step,shortest,lap = 2.05,0.05,4,0.2

-- Furniture and trees can be moved or felled. Decks far above the street leave the ground open.
local function standing(b)
    local y = b.y or 0
    return not b.vegetation and not b.model and y<4.6 and y+b.h>0.4
end

-- Distances run from the two street centrelines towards the middle of the block.
local function probe(cell,walls,axis)
    return function(depth,along)
        local u,v = depth,along
        if axis=="row" then u,v=v,u end
        local x,z = cell.x+(24-u)*cell.sx,cell.z+(24-v)*cell.sz
        for _,b in ipairs(walls) do
            if Collision.overlaps(b,x,z,0.001) then return true end
        end
        return false
    end
end

-- Find the wall a short way behind the apron and follow it to its far end.
local function strip(cell,walls,axis,from)
    local hit = probe(cell,walls,axis)
    local along = probes[axis]
    local depth
    for i=0,gap/step do
        if hit(wall+i*step,along) then depth=wall+i*step break end
    end
    if not depth or depth==wall then return end
    local finish = along
    while finish<48 and hit(depth+lap,finish+0.25) do finish = finish+0.25 end
    if finish-from<shortest then return end
    return {axis=axis,from=from,finish=finish,depth=depth+lap}
end

-- Pave the leftover ground between the aprons of a corner plot and the walls standing just behind them.
function Flanks.find(cell)
    local walls = {}
    for _,b in ipairs(cell.solids) do
        if standing(b) then walls[#walls+1]=b end
    end
    local column = strip(cell,walls,"column",wall)
    local row = strip(cell,walls,"row",column and column.depth or wall)
    local strips = {column}
    strips[#strips+1] = row
    return strips
end

return Flanks
