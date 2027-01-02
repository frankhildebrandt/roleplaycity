local Faces = require("games.linden.klint.homes.dressing.faces")
local Finish = require("games.linden.klint.homes.finish")
local M = require("games.linden.scenery.materials")
local shade = require("games.linden.klint.homes.dressing.walls").shade
local Ceiling = {}
local beam,plaster = M.planks+0x5b4230,0xece7dc

-- A moulding where the walls meet the ceiling, in one or two steps.
function Ceiling.cornice(mesh,level,list,steps)
    local top = level.y+level.clear
    for _,f in ipairs(list) do
        if math.abs(f.high-top)<0.01 then
            Faces.strip(mesh,f,top-0.06*steps,top,0.02+0.008*steps,plaster)
            if steps>1 then Faces.strip(mesh,f,top-0.05,top,0.075,plaster) end
        end
    end
end

local function lamps(level,space)
    local list = {}
    for _,l in ipairs(level.lamps) do if l.space==space then list[#list+1] = l end end
    return list
end

-- A plaster rose around every lamp.
function Ceiling.rose(k,level,space)
    for _,l in ipairs(lamps(level,space)) do
        k:post(l.x,level.clear-0.022,l.z,0.4,0.022,plaster,0.43,16)
        k:post(l.x,level.clear-0.036,l.z,0.27,0.015,shade(plaster,-0.05),0.3,16)
    end
end

-- Timber across the shorter way, a lamp keeps its own field.
function Ceiling.beams(k,level,space)
    local across = space.x2-space.x1>space.z2-space.z1
    local from,to = across and space.x1 or space.z1,across and space.x2 or space.z2
    local count = math.floor((to-from)/1.5)
    for i=1,count do
        local at = from+(to-from)*i/(count+1)
        local near = false
        for _,l in ipairs(lamps(level,space)) do near = near or math.abs((across and l.x or l.z)-at)<0.34 end
        if not near then
            local x,z = across and at or (space.x1+space.x2)/2,across and (space.z1+space.z2)/2 or at
            k:box(x,level.clear-0.07,z,across and 0.13 or space.x2-space.x1-0.02,0.14,across and space.z2-space.z1-0.02 or 0.13,beam)
        end
    end
end

-- Heating pipes below the ceiling along the longer wall, on the side that the seed picks.
function Ceiling.pipes(k,level,space,dice)
    local across = space.x2-space.x1>space.z2-space.z1
    local back,paint = dice:chance(50),dice:pick({M.iron+0x8b8676,M.iron+0x77694f,M.iron+0xa39c88})
    for i=1,2 do
        local y,off,r = level.clear-0.1,0.34+i*0.09,i==1 and 0.03 or 0.021
        if across then
            local z = back and space.z1+off or space.z2-off
            k:rod(space.x1+0.02,y,z,space.x2-0.02,y,z,r,paint,6)
        else
            local x = back and space.x1+off or space.x2-off
            k:rod(x,y,space.z1+0.02,x,y,space.z2-0.02,r,paint,6)
        end
    end
    local long = across and space.x2-space.x1 or space.z2-space.z1
    for i=1,math.floor(long/1.6) do
        local at = (across and space.x1 or space.z1)+i*1.6-0.8
        local off = 0.475
        local x = across and at or back and space.x1+off or space.x2-off
        local z = across and (back and space.z1+off or space.z2-off) or at
        k:box(x,level.clear-0.055,z,across and 0.03 or 0.2,0.11,across and 0.2 or 0.03,M.iron+0x514c42)
    end
end

-- Old water marks that fade into the paint.
function Ceiling.stains(k,level,space,dice)
    local color = Finish.ceiling(level.building)
    local tint = k.g:vertexColors(shade(color,-0.24),color,color)
    for _=1,dice:roll(2) do
        local x,z = dice:between(space.x1+0.8,space.x2-0.8),dice:between(space.z1+0.8,space.z2-0.8)
        local r,y = dice:between(0.35,0.7),level.clear-0.004
        local function rim(i) return r*(1+0.2*math.sin(i%10*2.4+r*9)),i*math.pi/5 end
        for i=1,10 do
            local p,from = rim(i)
            local q,to = rim(i+1)
            k:tri(x,y,z,x+p*math.cos(from),y,z+p*math.sin(from),x+q*math.cos(to),y,z+q*math.sin(to),tint)
        end
    end
end

return Ceiling
