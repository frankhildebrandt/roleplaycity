-- Pitched roofs: windows in the slope, a ridge and a guard against snow. They keep to the plane of the tiles.
local M = require("games.linden.scenery.materials")
local Spot = require("games.linden.scenery.rooftops.spot")
local dice = require("games.linden.scenery.rooftops.dice")
local Slopes = {}
local lead,frame,pane = M.iron+0x454d50,M.iron+0x2f3638,M.glass+0x5a7078

-- The ridge runs along X of the piece, one slope falls towards each side. X counts from its left to its right as seen
-- from below the eaves.
local function sheet(s,roof,side,x,w,from,to,lift,color)
    local function corner(u,t) return {u*side,roof.high-(roof.high-roof.low)*t+lift,side*roof.half*t} end
    s:quad(corner(x-w/2,to),corner(x+w/2,to),corner(x+w/2,from),corner(x-w/2,from),color)
end

-- A gable over this width and depth. The chimney stands on the right half of the rear slope, that quarter has no window.
function Slopes.draw(k,w,d,low,high,alongX,seed)
    if k.detail>2 then return end
    local roll = dice(seed)
    local s = Spot.new(k,0,0,0,alongX and 0 or 1)
    local length,roof = alongX and w or d,{low=low,high=high,half=(alongX and d or w)/2}
    local rear = alongX and -1 or 1
    for side=-1,1,2 do
        for i=-1,1,2 do
            if roll()<0.72 and not (side==rear and i==rear) then
                local x,tall = i*length*(0.3+0.08*roll()),roll()<0.5 and 0.24 or 0.3
                sheet(s,roof,side,x,1.15,0.38,0.38+tall,0.05,frame)
                sheet(s,roof,side,x,0.95,0.4,0.36+tall,0.065,pane)
            end
        end
        if k.detail<2 then sheet(s,roof,side,0,length-0.1,0,0.035,0.04,lead) end
        if k.detail==0 then sheet(s,roof,side,0,length-0.5,0.9,0.915,0.16,frame) end
    end
end

return Slopes
