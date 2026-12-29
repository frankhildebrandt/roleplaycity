local M = require("games.linden.scenery.materials")
local Prints = {}
local iron, paper = M.iron+0x25282a, M.wear+0xcebc98
local ink = M.wear+0x292d30

-- A cut-paper skyline, with one exposed corner of the previous bill.
local function bill(k,x,y,z,w,h,paint,seed)
    k:panel(x,y,z,w,h,paper)
    k:tri(x-w/2,y+h/2,z+0.009, x-w/2,y+h*0.23,z+0.009, x-w*0.16,y+h/2,z+0.009,ink)
    k:panel(x+w*0.18,y+h*0.17,z+0.012,w*0.43,h*0.36,paint)
    for i=-2,2 do
        local rise = h*(0.14+(seed+3*i*i+i)%7*0.056)
        k:panel(x+w*i*0.17,y-h*0.32+rise/2,z+0.025,w*0.155,rise,ink)
    end
    k:panel(x-w*0.08,y-h*0.4,z+0.014,w*0.7,h*0.042,paint)
end

-- Reuse a single street window as a recessed flyposting case, clear of the sill and meter box.
function Prints.case(k,b,side,paint,seed)
    local span = b.w/2-3.57
    if span<2.63 then return end
    local pitch = span/math.floor(span/2.63)
    local w = math.min(2.34,pitch-0.64,2*span-pitch-1.42)
    local x,z = side*(3.25+pitch/2), b.d/2
    k:box(x,1.94,z+0.08,w,1.84,0.22,iron)
    k:box(x,2.88,z+0.14,w+0.12,0.085,0.42,iron)
    if k.detail>0 then return end
    k:panel(x,1.94,z+0.205,w-0.16,1.67,M.wear+0x756856)
    local width = w*0.41
    bill(k,x-w*0.218,1.98,z+0.223,width,1.34,paint,seed)
    if seed%3~=0 then
        bill(k,x+w*0.218,1.84,z+0.226,width,1.25,M.wear+0x835044,seed+3)
    end
end

-- Double strokes across the lower shutter leave its vision strip and both guides exposed.
function Prints.tag(k,z,seed,paint)
    local x = (seed%11-5)*0.18
    for i=-2,2 do
        local u = x+i*0.52
        local h = 0.6+(seed+i*i+3*i)%9*0.084
        local lean = i%2==0 and 0.43 or -0.29
        local d = z+0.136+i*0.004
        k:tri(u-0.31,0.65,d, u+0.18,0.69,d, u+lean,0.78+h,d,ink)
        k:tri(u-0.23,0.71,d+0.024, u+0.12,0.76,d+0.024, u+lean,0.69+h,d+0.024,paint)
        if i%2==0 then k:panel(u-0.14,0.61,d+0.031,0.027,0.37,paint) end
    end
    k:tri(x-1.6,0.52,z+0.19, x+1.85,0.91,z+0.19, x-0.91,0.88,z+0.19,paper)
end

return Prints
