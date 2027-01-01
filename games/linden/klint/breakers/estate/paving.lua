local M = require("games.linden.scenery.materials")
local Pool = require("games.linden.klint.breakers.estate.site").pool
local stone = M.concrete+0xcfc6b5
local Paving = {terrace=0.11,yard=0.06}

-- Sheets of stone around the pool, grey blocks beneath the lounge and two beds of light gravel. Each lists its corners and height.
local fields = {
    {-12,12,0,5.6,Paving.terrace,"slab"},
    {-12.6,Pool.u1,5.6,15.8,Paving.terrace,"slab"},
    {Pool.u2,3,5.6,15.8,Paving.terrace,"slab"},
    {Pool.u1,Pool.u2,5.6,Pool.v1,Paving.terrace,"slab"},
    {Pool.u1,Pool.u2,Pool.v2,15.8,Paving.terrace,"slab"},
    {3,19.4,5.6,8.4,Paving.yard,"block"},
    {9.6,19.4,8.4,17,Paving.yard,"block"},
    {3,6.2,8.4,17,Paving.yard,"block"},
    {6.2,9.6,15.6,17,Paving.yard,"block"},
    {6.2,9.6,8.4,15.6,0.05,"gravel"},
    {-12.2,-5.8,18.2,24.6,0.05,"gravel"},
}
-- The model of the yard brings its own blocks.
local colors = {slab=stone,gravel=M.gravel+0xd8c6a2}

local function at(u,v)
    for _,f in ipairs(fields) do
        if u>=f[1] and u<=f[2] and v>=f[3] and v<=f[4] then return f end
    end
end

function Paving.height(u,v)
    local field = at(u,v)
    return field and field[5]
end

-- What the steps of a visitor sound like here.
function Paving.surface(u,v)
    local field = at(u,v)
    return field and (field[6]=="gravel" and "gravel" or "paving")
end

-- Open joints divide the sheets into squares of 1.2 metres.
local function joints(k,f)
    local u1,u2,v1,v2,y = f[1],f[2],f[3],f[4],f[5]+0.002
    for u=math.ceil(u1/1.2)*1.2,u2,1.2 do k:joint(u,y,(v1+v2)/2,0.014,v2-v1,0.5) end
    for v=math.ceil(v1/1.2)*1.2,v2,1.2 do k:joint((u1+u2)/2,y,v,u2-u1,0.014,0.5) end
end

function Paving.draw(k)
    for _,f in ipairs(fields) do
        local u,v,w,d,color = (f[1]+f[2])/2,(f[3]+f[4])/2,f[2]-f[1],f[4]-f[3],colors[f[6]]
        if color then k:box(u,f[5]/2-0.1,v,w,f[5]+0.2,d,color) end
        if k.detail==0 and f[6]=="slab" then joints(k,f) end
    end
end

return Paving
