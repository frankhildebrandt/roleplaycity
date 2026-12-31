local M = require("games.linden.scenery.materials")
local Foliage = require("games.linden.scenery.nature.foliage")
local Plants = require("games.linden.scenery.nature.plants")
local Crate = require("games.linden.scenery.planter.crate")
local row = require("games.linden.scenery.planter.row")
local Planting = {}
local shells = {finance=M.concrete+0x626563,luxury=M.concrete+0xafa38c,terminal=M.concrete+0x86867b}
local leaves = M.palette(M.leaves,{
    {0x233d30,0x325540,0x477854,0x6a9558,0x91aa62},
    {0x394524,0x506334,0x69813c,0x95a64b,0xb0be65},
    {0x344c44,0x466359,0x628370,0x8fa17c,0xb9c594},
})
-- Single leaves have no leaf texture. Their tones follow the palettes above.
local greens = {{0x3d6b49,0x4f8055,0x6a9558},{0x566d38,0x6f8840,0x8a9f49},{0x4f6f64,0x638371,0x83987a}}

-- Stagger the evergreen mounds behind drifts of one flower colour per bed.
function Planting.border(k,width,seed,coastal)
    local n = math.max(2,math.ceil(width/0.61))
    local colors = leaves[coastal and 3 or seed%2+1]
    local bloom = math.floor(seed/7)%4/4
    for i=1,n do
        local phase = seed+17*i
        local u = (width-0.74)*((i-1)/(n-1)-0.5)
        local v = 0.057*math.sin(phase)-0.04
        local x,z = k.x+u*k.c+v*k.s,k.z-u*k.s+v*k.c
        local h = 0.21+0.07*math.sin(phase*1.7)
        Foliage.tuft(k.g,x,k.y+h,z,0.36,h,phase,colors,3,5,k.detail==0)
        if k.detail==0 then
            Foliage.spray(k.g,x,k.y+h,z,0.396,h*1.17,phase,colors,3,13)
            if coastal and i%3==1 then
                Plants.patch(k.g,x,k.y,z,"sand",phase%23/23)
            elseif (i+seed)%3~=0 then
                Plants.patch(k.g,x+0.19*k.s,k.y,z+0.19*k.c,"grass",0.1+phase%11*0.003,bloom)
            end
        end
    end
end

-- Leave the central loading door clear and use the spare bay on narrow frontages.
function Planting.offset(b)
    if b.levels or b.store or b.w<17 or b.style=="mill" then return end
    local residential = b.style=="estate" or b.style=="tenement"
    if math.floor(b.seed/19)%5 >= (residential and 3 or 2) then return end
    local sign = b.seed%2==0 and 1 or -1
    local u = b.w<24 and -sign*5.95 or sign*(b.w/2-6.84)
    if math.abs(u)>=(b.shop and 9 or 5.5) then return u end
end

-- Sink the plinth into the sloped apron while keeping the soil level.
function Planting.trough(k,item)
    if k.detail>1 then return end
    local w = item.w
    local shell = shells[item.style] or (item.seed%2==0 and M.planks+0x85563c or M.iron+0x385950)
    k:box(0,0.112,0,w-0.06,0.39,0.72,shell)
    k:box(0,0.296,0,w,0.068,0.78,shell)
    Crate.earth(k,w-0.13,0.65,0.331,M.soil+0x493729)
    local tone = item.style=="quay" and 3 or item.seed%2+1
    row(k:at(0,0.331,0),w,math.max(4,math.floor(w/0.84)),item.seed,leaves[tone],greens[tone])
end

-- Short volunteers hug the seam between a wall and the pavement.
function Planting.weeds(k,seed)
    local biome = seed%3==0 and "rock" or "grass"
    for i=-2,2 do
        local u,v = i*0.18,0.064*math.sin(seed+i*5)
        local x,z = k.x+u*k.c+v*k.s,k.z-u*k.s+v*k.c
        local phase = (seed+i*13)%37/37
        if i==0 and seed%4==0 then
            Plants.patch(k.g,x,k.y,z,"grass",phase,0,0.26)
        else
            Plants.sprig(k.g,x,k.y,z,biome,phase)
        end
    end
end

function Planting.yard(k,item)
    if item.kind~="fence" and item.kind~="dumpster" and item.kind~="scrap" then return end
    local seed = item.seed+math.floor(item.x)
    if seed%3==1 then return end
    local u = item.w*(seed%9-4)*0.064
    Planting.weeds(k:at(u,0,item.d/2+0.07),seed)
end

return Planting
