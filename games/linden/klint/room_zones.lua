local Zones = {}
local glow = 0x01ffe6b8

-- A layout lists standing tables and posts as {x,z}, screens and islands as {x,z,width,depth,height}.
-- Its obstacles use the same lists as the drawing, so both stay in step.
function Zones.solids(layout)
    local solids = {}
    for _,t in ipairs(layout.tables or {}) do solids[#solids+1] = {t[1],t[2],0.66,0.66,1.12} end
    for _,p in ipairs(layout.posts or {}) do solids[#solids+1] = {p[1],p[2],0.18,0.18,layout.ceiling} end
    for _,name in ipairs({"screens","islands"}) do
        for _,s in ipairs(layout[name] or {}) do solids[#solids+1] = s end
    end
    return solids
end

local function standing(k,x,z,layout)
    k:post(x,0,z,0.26,0.035,layout.iron,0.2,16)
    k:post(x,0.035,z,0.036,1.045,layout.iron,nil,8)
    k:post(x,1.08,z,0.38,0.04,layout.wood,nil,20)
    if k.detail==0 then k:loop(x,1.1,z,0.38,0.38,0.014,layout.ink,false,20) end
end

local function post(k,x,z,layout)
    k:box(x,layout.ceiling/2,z,0.16,layout.ceiling,0.16,layout.wood)
    k:box(x,0.12,z,0.22,0.24,0.22,layout.iron)
    k:box(x,layout.ceiling-0.32,z,0.2,0.06,0.2,layout.iron)
end

-- Local X runs along the screen. Its posts stand a little above the cap and in front of the kick plate.
local function screen(k,length,height,layout)
    k:box(0,0.06,0,length-0.01,0.12,0.09,layout.iron)
    k:box(0,height/2+0.05,0,length-0.04,height-0.14,0.05,layout.panel)
    k:box(0,height-0.03,0,length,0.05,0.15,layout.wood)
    local bays = math.max(1,math.floor(length/0.8+0.5))
    for i=0,bays do
        local tall = height+(i%bays==0 and 0.06 or -0.06)
        k:box((i/bays-0.5)*(length-0.09),tall/2,0,0.09,tall,0.1,layout.wood)
    end
    if k.detail>0 then return end
    for s=-1,1,2 do k:box(0,height-0.15,s*0.032,length-0.1,0.02,0.012,layout.ink) end
end

-- The shade hangs at y above a table. Its cable ends at the ceiling.
function Zones.pendant(k,x,z,y,layout)
    k:rod(x,y+0.24,z,x,layout.ceiling,z,0.008,layout.iron,4)
    k:post(x,y+0.17,z,0.05,0.09,layout.ink,nil,10)
    k:post(x,y,z,0.24,0.18,layout.shade,0.06,16)
    k:post(x,y-0.006,z,0.21,0.012,glow,nil,16)
end

function Zones.draw(k,layout)
    for _,t in ipairs(layout.tables or {}) do standing(k,t[1],t[2],layout) end
    for _,p in ipairs(layout.posts or {}) do post(k,p[1],p[2],layout) end
    for _,s in ipairs(layout.screens or {}) do
        local along = s[4]>s[3]
        screen(k:at(s[1],0,s[2],along and 90 or 0),math.max(s[3],s[4]),s[5],layout)
    end
    for _,p in ipairs(layout.pendants or {}) do Zones.pendant(k,p[1],p[2],p[3],layout) end
end

return Zones
