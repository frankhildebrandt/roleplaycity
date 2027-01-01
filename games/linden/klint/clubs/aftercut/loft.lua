local M = require("games.linden.scenery.materials")
local Loft = {}
local girder,deck = M.iron+0x5a4f58,M.iron+0x3a3a46
local zinc,hanger = M.iron+0x8d9299,M.iron+0x3b3c44
local sprinkler,cable = M.iron+0x8c3029,0x15151c
local beams = {-2.6,-5.2,-10,-14.9,-17.3}
local duct = {x=-3.55,y=3.19,r=0.235,from=-0.55,to=-17.95}
local tray = {x=3.24,y=3.3,w=0.3,from=-0.5,to=-17.9}

-- Rolled steel carries the factory floor above. The lower flange stays clear of the ducts.
local function girders(k)
    for _,z in ipairs(beams) do
        k:box(0,3.6,z,13.9,0.25,0.026,girder)
        k:box(0,3.469,z,13.9,0.026,0.17,girder)
        if k.detail==0 then
            for s=-1,1,2 do
                for i=0,2 do k:box(s*(1.1+i*2.3),3.6,z,0.016,0.24,0.15,girder) end
                k:box(s*6.9,3.36,z,0.12,0.2,0.24,girder)
            end
        end
    end
end

-- Ribs of the profiled sheet run with the hall.
local function sheeting(k)
    for i=-13,13 do k:box(i*0.5,3.73,-9,0.2,0.05,17.9,deck) end
end

-- The supply duct hangs on straps. Spiral seams and grilles break up the long tube.
local function ventilation(k)
    local d,n = duct,k.detail==0 and 20 or 10
    k:rod(d.x,d.y,d.from,d.x,d.y,d.to,d.r,zinc,n)
    if k.detail>0 then return end
    for i=0,18 do
        local z = d.from-0.3-i*0.94
        k:rod(d.x,d.y,z,d.x,d.y,z-0.022,d.r+0.008,zinc,n)
    end
    for i=0,5 do
        local z = d.from-1.2-i*3
        k:rod(d.x,d.y,z,d.x,d.y,z-0.05,d.r+0.02,hanger,n)
        for s=-1,1,2 do k:post(d.x+s*(d.r+0.01),d.y,z-0.025,0.007,3.75-d.y,hanger) end
        if i<5 then
            k:box(d.x+0.18,d.y-0.15,z-1.4,0.16,0.05,0.74,hanger,0)
            for j=-4,4 do k:box(d.x+0.2,d.y-0.178,z-1.4+j*0.078,0.13,0.012,0.022,zinc) end
        end
    end
    k:rod(d.x,d.y,d.from+0.001,d.x,d.y,d.from+0.02,d.r*0.9,hanger,n)
    for i=-3,3 do k:box(d.x,d.y+i*0.056,d.from+0.026,2*math.sqrt((d.r*0.88)^2-(i*0.056)^2),0.014,0.012,zinc) end
end

-- Power and signal run in an open ladder. Two leads leave it above the booth.
local function cables(k)
    local t = tray
    for s=-1,1,2 do k:box(t.x+s*t.w/2,t.y,(t.from+t.to)/2,0.016,0.07,t.from-t.to,hanger) end
    for i=0,math.floor((t.from-t.to)/0.42) do k:box(t.x,t.y-0.02,t.from-i*0.42,t.w,0.016,0.03,hanger) end
    for i=0,5 do
        for s=-1,1,2 do k:post(t.x+s*(t.w/2+0.012),t.y-0.03,-1.3-i*3,0.006,3.75-t.y,hanger) end
    end
    for i,r in ipairs({0.019,0.013,0.024,0.011}) do
        local x = t.x-0.13+i*0.052
        k:rod(x,t.y+r,t.from-0.1,x+0.02,t.y+r,-9,r,i==2 and 0x243a4a or cable,6)
        k:rod(x+0.02,t.y+r,-9,x-0.01,t.y+r,t.to,r,i==2 and 0x243a4a or cable,6)
    end
    for s=-1,1,2 do
        local z = -10+s*1.62
        k:cord(0.013,cable,{t.x+0.1,t.y+0.03,z, t.x+0.24,t.y-0.02,z, t.x+0.8,t.y-0.16,z+0.02,
            5.4,t.y-0.02,z+0.03, 6.72,t.y+0.06,z, 6.94,t.y-0.02,z, 6.94,1.1,z})
    end
end

-- A wet pipe with an upright head every three metres, and the old red paint still on it.
local function sprinklers(k)
    for _,x in ipairs({-6.3,5.75}) do
        k:rod(x,3.34,-0.4,x,3.34,-17.95,0.03,sprinkler,8)
        for i=0,5 do
            local z = -1.35-i*3
            k:rod(x,3.34,z-0.04,x,3.34,z+0.04,0.041,sprinkler,8)
            k:post(x,3.25,z,0.011,0.07,zinc)
            k:post(x,3.235,z,0.032,0.006,zinc,nil,8)
            k:post(x,3.36,z+0.3,0.008,0.39,hanger)
        end
    end
end

function Loft.draw(k)
    girders(k)
    ventilation(k)
    if k.detail>0 then return end
    sheeting(k)
    cables(k)
    sprinklers(k)
end

return Loft
