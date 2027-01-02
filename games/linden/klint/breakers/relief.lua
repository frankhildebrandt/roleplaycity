-- Order on walls that have no windows because of the rooms behind them: slabs in bond or belt courses, and one field
-- over the full height that catches light and shade.
local M = require("games.linden.scenery.materials")
local Foliage = require("games.linden.scenery.nature.foliage")
local Cladding = require("games.linden.klint.breakers.cladding")
local Relief = {}
local leaves = M.palette(M.leaves,{0x2d4026,0x3c5630,0x4f6e3b,0x6a8849,0x87a25b})

local function slats(k,p,x,z,w,low,high)
    k:panel(x,(low+high)/2,z+0.014,w+0.18,high-low+0.18,p.metal)
    k:panel(x,(low+high)/2,z+0.022,w,high-low,p.wood)
    local count = math.floor(w/0.3)
    for i=1,count do k:box(x+(i-(count+1)/2)*w/count,(low+high)/2,z+0.07,0.1,high-low,0.12,p.wood) end
end

local function fins(k,p,x,z,w,low,high)
    local count = math.floor(w/0.52)
    for i=1,count do k:box(x+(i-(count+1)/2)*w/count,(low+high)/2,z+0.06,0.17,high-low,0.16,p.trim) end
end

-- Steel cables carry an evergreen climber that grows thinner towards the top.
local function climber(k,p,x,z,w,low,high,seed)
    for i=0,3 do k:box(x+(i/3-0.5)*w,(low+high)/2,z+0.06,0.03,high-low,0.03,p.metal) end
    local rows,rise = math.floor((high-low)/0.85),0.85
    k.g:plant(k.x,k.y+low,k.z,high-low,0.1)
    for i=1,rows do
        for j=-1.5,1.5 do
            local wild = math.sin(seed*1.7+i*12.9+j*78.2)
            if wild<1.5-1.2*i/rows then
                local own = k:at(x+(j*0.24+wild*0.07)*w,low+(i-0.6+0.25*math.abs(j))*rise,z+0.07)
                Foliage.spray(k.g,own.x,own.y,own.z,0.64+0.1*wild,0.72,seed+i*3+j,leaves,3,9,true)
            end
        end
    end
    k.g:still()
end

local kinds = {slats,climber,fins}

function Relief.width(w) return math.min(3.6,w*0.34) end

-- Where the field stands and which kind it is. Far off only the timber keeps its colour.
function Relief.field(b,side,w)
    local pick = (math.floor(b.seed/7)+side)%#kinds+1
    return (b.seed%2==0 and 0.2 or -0.2)*w,pick
end

function Relief.draw(k,b,x,w,z,low,high,side)
    local p,pitch = b.palette,b.h/b.floors
    if p.bond and w>3 then Cladding.bond(k,x,(low+high)/2,z,w,high-low,p.bond)
    else
        for y=math.ceil((low+0.1)/pitch)*pitch-0.3,high-0.2,pitch do
            if y>low+0.2 then k:box(x,y,z,w-0.01,0.14,0.09,p.trim) end
        end
    end
    if w<4 or high-low<pitch then return end
    local shift,pick = Relief.field(b,side,w)
    local from = pick==2 and low+0.2 or math.max(low,pitch)+0.5
    kinds[pick](k,p,x+shift,z,Relief.width(w),from,high-0.5,b.seed)
end

-- The same timber field without its slats.
function Relief.far(k,b,x,w,z,low,high,side)
    if side==2 or w<4 or high-low<b.h/b.floors then return end
    local shift,pick = Relief.field(b,side,w)
    if pick>1 then return end
    local from = math.max(low,b.h/b.floors)+0.5
    k:panel(x+shift,(from+high-0.5)/2,z+0.03,Relief.width(w),high-0.5-from,b.palette.wood)
end

return Relief
