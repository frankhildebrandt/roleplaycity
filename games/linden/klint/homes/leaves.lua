local M = require("games.linden.scenery.materials")
local Leaves = {}
local steel,brass,dark = M.iron+0x4c5554,M.lacquer+0xb8965c,M.iron+0x2b3032
local clear = M.glazing
local rooms = {reich=0xf0eadc,gehoben=0xe9e2d2,mittel=0xe2dac6,arm=0xcbbfa4,slum=0xa79b80}
local flats = {
    reich={0x33271f,0x2c3a38},gehoben={0x5c3a28,0x2f4640,0x3a3f4b},mittel={0x7a4a30,0x3f5a56,0x6b3b33,0x51606b},
    arm={0x5f6b5c,0x7d5a40,0x6a4640},slum={0x6d6654,0x5b4f42},
}
local fronts = {0x2f4a45,0x6d2f2a,0x33425a,0x8a6334,0x40453f,0x574067}

local function pick(list,seed) return list[seed%#list+1] end

-- Neighbours may paint their doors alike, but never the whole landing.
function Leaves.tint(b,spec)
    if spec.paint then return spec.paint end
    local unit,style = spec.unit,spec.style
    local class = unit and unit.category or b.category
    if style=="room" then return M.lacquer+rooms[class]
    elseif style=="flat" then return M.planks+pick(flats[class],unit.seed)
    elseif style=="house" then return M.lacquer+pick(fronts,unit.seed*3+b.number)
    elseif style=="street" then return M.lacquer+pick(fronts,b.seed)
    elseif style=="lobby" then return dark
    elseif style=="service" then return M.iron+0x5c6560
    elseif style=="terrace" then return M.lacquer+(class=="arm" and 0xd9d6cb or 0x3a4244) end
end

-- Frames are matt like the skirting. Flat doors share their tone with it, doors of steel their paint. All others stand
-- in the light joinery of the rooms, a shade darker than the leaves because the walls are nearly as light.
function Leaves.frame(b,spec)
    local style = spec.style
    if spec.paint or style=="service" then return Leaves.tint(b,spec) end
    if style=="flat" then return Leaves.tint(b,spec)%0x1000000 end
    return rooms[spec.unit and spec.unit.category or b.category]-0x26282a
end

local function handle(g,x,h)
    for side=-1,1,2 do
        g:box(x,1.03,side*0.055,0.05,0.2,0.02,brass)
        g:box(x-(x>0 and 0.05 or -0.05),1.06,side*0.085,0.13,0.022,0.022,brass)
    end
    if h>2 then g:box(x,1.32,0,0.045,0.045,0.1,brass) end
end

-- A leaf that slides into the wall has shallow grips instead, nothing may stand out into the masonry.
local function grip(g,x)
    for side=-1,1,2 do
        g:box(x,1.05,side*0.033,0.055,0.19,0.004,brass)
        g:box(x,1.05,side*0.035,0.033,0.15,0.002,dark)
    end
end

local function glazed(g,w,h,rail,bottom)
    g:box(0,bottom/2,0,w,bottom,0.06,rail)
    g:box(0,h-0.07,0,w,0.14,0.06,rail)
    for side=-1,1,2 do g:box(side*(w/2-0.06),(h+bottom)/2,0,0.12,h-bottom,0.06,rail) end
    g:box(0,(h-0.14+bottom)/2,0,w-0.24,h-0.14-bottom,0.014,clear)
end

local function panelled(g,w,h,color,rows)
    g:box(0,h/2,0,w,h,0.045,color)
    local size = (h-0.3)/rows
    for side=-1,1,2 do
        for i=1,rows do
            for half=-1,1,2 do
                g:box(half*w*0.225,0.15+(i-0.5)*size,side*0.026,w*0.36,size-0.14,0.012,color)
            end
        end
    end
end

-- The latch sits opposite the hinge. Both faces are finished. A sliding leaf disappears in the wall.
function Leaves.draw(g,style,w,h,color,hinge,sliding)
    local latch = -hinge*(w/2-0.09)
    if style=="lobby" then return glazed(g,w,h,color,0.12)
    elseif style=="terrace" then
        glazed(g,w,h,color,0.16)
        for side=-1,1,2 do g:box(latch,1.05,side*0.05,0.03,0.34,0.03,dark) end
        return
    elseif style=="street" then glazed(g,w,h,color,0.62)
    elseif style=="house" then
        panelled(g,w,h*0.72,color,2)
        g:box(0,h*0.86,0,w,h*0.28,0.045,color)
        g:box(0,h*0.86,0,w*0.62,h*0.15,0.052,clear)
    elseif style=="service" then
        g:box(0,h/2,0,w,h,0.05,color)
        for side=-1,1,2 do g:box(0,0.16,side*0.03,w-0.08,0.24,0.012,steel) end
    else panelled(g,w,h,color,style=="flat" and 3 or 2) end
    if sliding then grip(g,latch) else handle(g,latch,h) end
end

return Leaves
