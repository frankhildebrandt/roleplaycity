local Frame = require("games.linden.scenery.city.frame")
local curb = require("games.linden.klint.furniture.curb")
local City = require("games.linden.scenery.city.fixtures")
local Local = require("games.linden.klint.furniture.fixtures")
local Repairs = require("games.linden.scenery.traces.models.repairs")
local Spills = require("games.linden.scenery.traces.models.spills")
local Furniture = {}
local abs = math.abs

local frontage = {
    tenement = {"bike","dumpster","bin","mailbox","hydrant","bike"},
    estate = {"mailbox","bike","bin","hydrant","dumpster"},
    mill = {"freight","fence","dumpster","hydrant"},
    loft = {"bike","pillar","books","bike","box","mailbox"},
    luxury = {"box","hedge","box","bike","mailbox"},
    finance = {"hedge","box","mailbox","bin","hedge"},
    quay = {"ice","bike","freight","bin","hydrant"},
}

-- A few residential window bays have become garage shutters (houses/street.lua).
local function acrossShutter(b, u, width)
    if b.style ~= "tenement" and b.style ~= "estate" then return false end
    local gap = b.shop and 7 or 2
    local span = b.w/2-gap-0.32
    local count = math.floor(span/2.63)
    local side = u > 0 and b.facing or -b.facing
    for i = 1, count do
        if (b.seed+i+side)%7 == 0 then
            local centre = gap+(i-0.5)*span/count
            if abs(abs(u)-centre) < (width+span/count)/2 then return true end
        end
    end
    return false
end

-- Fit against the facade inside the two-metre apron. Sidewalks stay three metres wide.
local function add(cell, b, kind, u, rear)
    local model = Local[kind] or City[kind]
    local w,d,h = unpack(model)
    if not rear and acrossShutter(b,u,w) then return end
    local sign = rear and -b.facing or b.facing
    local depth = b.d/2 + (rear and d/2+0.28 or 1)
    local x,z = b.x+u,b.z+sign*depth
    if abs(x-cell.x)+w/2 > 23.8 or abs(z-cell.z)+d/2 > 23.8 then return end
    for _, box in ipairs(cell.solids) do
        if abs(x-box.x) < (w+box.w)/2+0.06 and abs(z-box.z) < (d+box.d)/2+0.06 then return end
    end
    local item = {
        x=x,y=rear and 0 or 0.081,z=z,w=w,d=d,h=h,kind=kind,model=model,seed=b.seed,
        yaw=sign > 0 and 0 or math.pi,
    }
    cell.furniture[#cell.furniture+1] = item
    cell.solids[#cell.solids+1] = item
end

-- Preserve the centre of each loading bay and vary the service yards behind the blocks.
function Furniture.populate(cell)
    local style = cell.style
    local choices = frontage[style]
    if not choices then return end
    cell.furniture = {}
    local grand = style == "finance" or style == "luxury"
    for _, b in ipairs(cell.houses) do
        local sign = b.seed%2 == 0 and 1 or -1
        local side = sign*(b.w/2-2.53)
        local kind = choices[math.floor(b.seed/5)%#choices+1]
        if b.shop and b.w < 20 then kind = "bike" end
        add(cell,b,kind,side)
        if grand then
            add(cell,b,b.shop and "box" or "hedge",-side)
            add(cell,b,b.seed%3 == 0 and "cycles" or "lime",side,true)
        elseif style == "estate" or style == "tenement" then
            add(cell,b,"dumpster",-side,true)
            add(cell,b,b.seed%3 == 0 and "fence" or "scrap",side,true)
            if b.w > 24 and not b.store then add(cell,b,"scrap",-side) end
        else
            add(cell,b,b.seed%2 == 0 and "cycles" or "freight",-side,true)
            add(cell,b,style == "mill" and "scrap" or "dumpster",side,true)
        end
        if b.w > 24 then
            add(cell,b,b.seed%3 == 0 and "hydrant" or "bike",-sign*6.65)
        end
        curb(cell,b,acrossShutter)
    end
end

local function wear(k,cell)
    local s,t,n = cell.sx,cell.sz,cell.variant
    local x,z = s*(n%15-7),t*21
    if cell.grit then
        Repairs.nahtverguss(k:at(x,0.033,z,63))
        Repairs.kabelschlitz(k:at(x-2,0.032,z,22))
        Spills.schlammfahne(k:at(18.5*s,0.032,-8*t,n%51))
        Spills.reifenbogen(k:at(s*21,0.034,5*t,n%22))
    elseif n%3 == 0 then
        Repairs.plattentausch(k:at(16.33*s,0.151,z/4))
    end
end

function Furniture.draw(g,cell,detail)
    if not cell.furniture or detail > 2 then return end
    for _, item in ipairs(cell.furniture) do
        if detail < 2 or item.h > 2 then
            item.model.draw(Frame.new(g,cell,item,detail),item)
        end
    end
    if detail == 0 then
        wear(Frame.new(g,cell,{x=cell.x,y=0,z=cell.z,yaw=0},detail),cell)
    end
end

return Furniture
