local M = require("games.linden.scenery.materials")
local Profiles = require("games.linden.klint.homes.facade.profiles")
local Sills = {height=0.11,depth=0.15}
local clay = {M.concrete+0xab6243,M.concrete+0x90503d,M.lacquer+0x456456}
local leaves = M.palette(M.leaves,{0x405a38,0x647a44,0x798947})
local bloom = {0xd48b70,0xe3cd9f,0xb35b51}

-- A workbench or drying rack may already stand against this window. Leave room for the outer leaves.
local function clear(k,b,x,y,z,w)
    if not k.furniture then return true end
    local u,v = b:point(x,z)
    for _,item in ipairs(k.furniture) do
        if item.y+item.h>b.y+y and math.abs(v-item.z)<item.d/2+0.24
            and math.abs(u-item.x)<(item.w+w)/2+0.12 then return false end
    end
    return true
end

-- A shallow trough sits inside the lip, clear of the sash. Leaves grow from the soil at different angles.
local function herbs(k,b,o,seed)
    local w = 0.32+seed%4*0.055
    local x = o.at+(math.floor(seed/7)%2-0.5)*o.width*0.5
    local y,z = o.low,o.line+Sills.depth/2
    if not clear(k,b,x,y,z,w) then return false end
    local color = clay[math.floor(seed/3)%#clay+1]
    if b.layout=="trailer" or b.layout=="gallery" then color = M.iron+0x81887c
    elseif b.style=="luxury" then color = M.lacquer+0x3e5554 end
    local soil = Profiles.trough(k,x,y,z,w,color)
    for i=-3,3 do
        local u,v = x+i*w*0.13,soil
        local height = 0.085+(seed+i*3)%5*0.021
        local lean = i*0.024+(seed+i)%3*0.023-0.023
        local tip,mid = u+lean,u+lean*0.55
        local d = z+(i%3-1)*0.024
        local top = v+height
        k:tri(u,v,z,mid+0.034,v+height*0.56,d+0.028,tip,top,d,leaves[1+i%3])
        k:tri(u,v,z,tip,top,d,mid-0.034,v+height*0.56,d+0.028,leaves[1+(i+1)%3])
        if seed%4~=0 and i%3==0 then
            local bud = bloom[1+seed%3]
            k:tri(tip,top,d,tip+0.03,top+0.024,d+0.01,tip+0.007,top+0.048,d,bud)
            k:tri(tip,top,d,tip+0.007,top+0.048,d,tip-0.031,top+0.028,d+0.014,bud-0x160d08)
        end
    end
    return true
end

-- Water collects in one nick and trails down the wall. Tin bleeds rust, stone and timber darken.
local function drip(k,b,o,colors,seed)
    local side = math.floor(seed/4)%2==0 and -1 or 1
    local x = o.at+side*(o.width/2-0.09-seed%5*0.041)
    local y,z = o.low-Sills.height,o.line+Sills.depth+0.006
    if b.style=="luxury" then
        k:tri(x-0.08,y,z,x+0.057,y,z,x-0.01,y+0.017,z,colors.trim-0x12120d)
        return
    end
    local tin = b.skin=="trailer" or b.skin=="motel"
    local old = b.style=="tenement" or b.layout=="gallery" or tin
    local length = (old and 0.18 or 0.07)+seed%7*0.018
    local stain = tin and M.iron+0x995d40 or colors.wall-(old and 0x191913 or 0x10100d)
    k:tri(x-0.063,y,z,x+0.042,y,z,x+0.015,y+0.034,z,tin and stain or colors.trim-0x27241f)
    z = o.line+0.006
    k:tri(x-0.021,y,z,x-0.009,y-length,z,x+0.018,y,z,stain)
    if old then k:tri(x+0.03,y,z,x+0.04,y-length*0.57,z,x+0.054,y,z,stain) end
end

-- Only actual street windows have these sills. Shop displays and doors are absent from the room plan.
function Sills.draw(k,b,colors)
    local marks,first = 0
    for i,o in ipairs(b.plans[0].openings) do
        if o.face=="front" then
            local seed = b.seed+i*13
            if marks<3 and (marks==0 or seed%4==0) then
                drip(k,b,o,colors,seed)
                marks = marks+1
            end
            local unit = o.space.unit
            if o.space.kind=="living" and unit.furnished and seed%5<3 and (not first or o.at*first<0)
                and herbs(k,b,o,seed+unit.seed) then
                if b.layout~="gallery" or first then break end
                first = o.at
            end
        end
    end
end

return Sills
