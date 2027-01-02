local M = require("games.linden.scenery.materials")
local Crate = require("games.linden.scenery.planter.crate")
local sill = require("games.linden.scenery.planter.sill")
local plans = require("games.linden.klint.sills").oldtown
local iron, zinc = M.iron+0x303636, M.iron+0x797e78
local Storeys = require("games.linden.klint.oldtown.storeys")
local fabric = M.palette(M.wear,{0x31534f,0x964935,0xc0ad86,0x614651,0x384c63})
local accents = {}

function accents.planters(k,w,seed)
    k:box(0,0,0.22,w,0.26,0.39,M.planks+0x764731)
    k:box(0,0.122,0.22,w+0.07,0.052,0.43,iron)
    local earth = k:at(0,0.152,0.22)
    Crate.bed(earth,w-0.06,0.34,0,M.soil+0x493024)
    sill(earth,w-0.06,plans[seed%#plans+1])
end

function accents.canvas(k,w,seed,h)
    local color = fabric[seed%#fabric+1]
    k:box(0,h+0.08,0.41,w,0.082,0.83,color)
    k:box(0,h,0.82,w,0.19,0.06,color)
    k:box(0,h-0.059,0.854,w,0.022,0.012,0xe9d4a0)
    for s=-1,1,2 do k:rod(s*w*0.45,h-0.4,0,s*w*0.45,h,0.8,0.033,iron) end
end

function accents.shades(k,w,seed,h)
    for i=0,3 do k:box(0,h+0.16-i*0.1,0.16+i*0.16,w,0.062,0.175,zinc) end
    for s=-1,1,2 do k:rod(s*w*0.45,h+0.125,0,s*w*0.45,h-0.193,0.74,0.036,iron) end
end

function accents.lattice(k,w,seed,h)
    local height = h*0.62
    for s=-1,1,2 do
        k:box(s*w/2,height/2,0.25,0.061,height,0.34,iron)
        k:box(0,s*height/2+height/2,0.399,w,0.07,0.06,iron)
    end
    for i=-4,4 do k:box(i*w/10,height/2,0.399,0.028,height,0.028,iron) end
end

function accents.louvres(k,w,seed,h)
    k:box(0,h/2,0.14,w,h,0.15,iron)
    for i=1,7 do k:box(0,i*h/8,0.24,w-0.12,0.079,0.127,zinc) end
end

-- A reserved poster panel with weathered strips, fixed entirely within one industrial bay.
function accents.hoarding(k,w,seed,h)
    k:box(0,h/2,0.13,w,h,0.16,iron)
    k:box(0,h/2,0.218,w-0.13,h-0.14,0.028,M.wear+0x918878)
    for i=1,3 do
        k:box((i-2)*w*0.27,h*0.45+i*0.033,0.24,w*0.24,h*(0.39+(seed+i)%3*0.094),0.015,fabric[(seed+i)%#fabric+1])
    end
end

function accents.duct(k,w,seed,h)
    local r = math.min(0.26,w/5)
    k:post(0,0.01,0.32,r,h-0.01,zinc,nil,10)
    for i=0,2 do k:post(0,i*h/2,0.32,r+0.037,0.069,iron,nil,10) end
    for _,y in ipairs({0,h}) do k:rod(0,y,-0.01,0,y,0.32,r,zinc,10) end
end

-- Brackets project beyond the window units. Keep the opposite end bay clear of the stair flights.
local function laundry(k,b,p,x,width,y)
    if b.seed%3==0 or math.abs(x)-width/2<2.4 then return end
    if p.fixture=="bay" then
        local centre = (b.seed%2==0 and 1 or -1)*b.w*0.17
        if math.abs(x-centre)-width/2<2.4 then return end
    elseif p.fixture~="stairs" then
        return
    end
    local line = k:at(x,y,b.d/2+0.79)
    for s=-1,1,2 do
        local u = s*width/2
        line:rod(u,0,-0.83,u,0,0.05,0.028,iron)
        line:rod(u,0,0,0,-0.09,0,0.013,zinc)
    end
    for i=-1,1 do
        local u,v = i*width*0.32,-0.09+0.058*math.abs(i)
        local w,h = width*(i==0 and 0.32 or 0.23),0.49+(b.seed+3*i)%5*0.137
        line:box(u,v-h/2,0,w,h,0.045,fabric[(b.seed+i)%#fabric+1])
        line:box(u,v-h+0.085,0,w+0.01,0.038,0.056,0xe8dac0)
        for s=-1,1,2 do line:box(u+s*w*0.38,v,0,0.033,0.116,0.066,0xc09865) end
    end
end

-- Keep the loading hoist, central bays and ground-floor doors free.
return function(k,b,p)
    local count = math.max(2,math.floor(b.w/p.pitch))
    local step = b.w/count
    local x = p.side*(b.w-step)/2
    local floor = math.floor(b.seed/41)%math.min(3,b.floors-1)
    local middle,height = Storeys.window(b,p,floor+2)
    local y = middle-height/2
    local bay = k:at(x,y,b.d/2+0.11)
    local width = math.min(step-0.32,step*p.width+0.25)
    accents[p.accent](bay,width,b.seed,height)
    laundry(k,b,p,-x,math.min(2.62,step-0.26),y+height-0.23)
end
