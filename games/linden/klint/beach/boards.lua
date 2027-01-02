local Path = require("games.linden.klint.beach.path")
local Planks = require("games.linden.klint.beach.planks")
local Boards = {}
local teak,thick = Planks.teak,Planks.thick

-- Walk and ramp run on below the sun deck. Their ends sink a little, so only its own boards show there.
local function approach(points)
    local d,list = Path.deck,Planks.stations(points)
    for _,p in ipairs(list) do
        if math.abs(p.x-d.x)<d.w/2 and math.abs(p.z-d.z)<d.d/2 then p.y = p.y-0.005 end
    end
    return list
end
local lines = {approach(Path.walk),approach(Path.ramp)}

-- The sun deck stands on a closed skirt, so nobody looks through below the boards.
local function deck(k)
    local d = Path.deck
    local count = ({[0]=44,22,1,1})[k.detail]
    local depth = d.d/count
    k:box(d.x,d.y-thick-0.16,d.z,d.w-0.12,0.32,d.d-0.12,Planks.joist)
    for i=1,count do
        local z = d.z-d.d/2+(i-0.5)*depth
        local seam = k.detail==0 and ({-2.7,1.6,-0.4})[i%3+1] or 0
        for side=-1,1,2 do
            local edge = side*d.w/2
            k:box(d.x+(seam+edge)/2,d.y-thick/2,z,math.abs(edge-seam),thick,depth,teak[(i*5+side)%#teak+1])
        end
        if k.detail<2 then
            k:joint(d.x,d.y+Planks.lift,z+depth/2,d.w,Planks.gap,Planks.shade)
            k:joint(d.x+seam,d.y+Planks.lift,z,Planks.gap,depth,Planks.shade)
        end
    end
end

-- "k" is a frame at the origin of the world and "inside" tells which boards belong to the tile.
function Boards.draw(k,inside)
    for _,list in ipairs(lines) do Planks.line(k,list,Path.half,inside) end
    if inside(Path.deck.x,Path.deck.z) then deck(k) end
end

return Boards
