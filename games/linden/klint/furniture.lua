local Frame = require("games.linden.scenery.city.frame")
local Plan = require("games.linden.klint.plan")
local Planting = require("games.linden.klint.planting")
local curb = require("games.linden.klint.furniture.curb")
local avenue = require("games.linden.klint.furniture.avenue")
local doorstep = require("games.linden.klint.homes.doorstep")
local City = require("games.linden.scenery.city.fixtures")
local Local = require("games.linden.klint.furniture.fixtures")
local Scenes = require("games.linden.klint.furniture.scenes")
local Refuse = require("games.linden.klint.furniture.refuse")
local Yard = require("games.linden.klint.furniture.yard")
local alley = require("games.linden.klint.wear.alley")
local Walk = require("games.linden.klint.sidewalk")
local Repairs = require("games.linden.scenery.traces.models.repairs")
local Spills = require("games.linden.scenery.traces.models.spills")
local Furniture = {lights=Yard.lights}
local Profile = require("games.linden.klint.lanes.profile")
local abs = math.abs
local aisle = Profile.wall-Profile.slab+0.05

-- Clear the projecting sills, the rim of the poster column and the courtyard lime's crown.
local clubGap = {bike=0.2, newspapers=0.2, pillar=0.44, hedge=0.44, lime=1.5}
local function setback(b,kind,rear)
    return b.club and clubGap[kind] or (rear and 0.28 or 0.09)
end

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
function Furniture.acrossShutter(b, u, width)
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

-- Set each piece against the facade, on the sloping apron, and keep group arrival points clear.
local function add(cell, b, kind, u, rear)
    local model = Local[kind] or City[kind] or Scenes[kind] or Refuse[kind] or Yard.models[kind]
    local w,d,h = unpack(model)
    if not rear and Furniture.acrossShutter(b,u,w) then return end
    local sign = rear and -b.facing or b.facing
    local depth = b.d/2 + d/2 + setback(b,kind,rear)
    local x,z = b.x+u,b.z+sign*depth
    local yaw = sign > 0 and 0 or math.pi
    if b.club and kind=="hedge" and u*cell.sx>0 then
        -- Turn the corner planter along the side apron, clear of the salon's brass fanlights.
        x = cell.x+cell.sx*(24-(Profile.wall+Profile.slab)/2)
        z = b.z+sign*(b.d/2-w/2-1)
        w,d,yaw = d,w,cell.sx*math.pi/2
    end
    if abs(x-cell.x)+w/2 > 23.8 or abs(z-cell.z)+d/2 > 23.8 then return end
    if doorstep(x,z,w,d) then return end
    for _,stop in ipairs(Plan.stops) do
        if abs(x-stop.x)<2.4+w/2 and abs(z-stop.z)<2.4+d/2 then return end
    end
    for _, box in ipairs(cell.solids) do
        if abs(x-box.x) < (w+box.w)/2+0.06 and abs(z-box.z) < (d+box.d)/2+0.06 then return end
    end
    local item = {
        x=x,y=rear and 0 or Walk.lift(x,z),z=z,w=w,d=d,h=h,kind=kind,model=model,seed=b.seed,
        yaw=yaw,brittle=model.brittle,
    }
    if kind=="trough" then item.style=b.style end
    cell.furniture[#cell.furniture+1] = item
    cell.solids[#cell.solids+1] = item
    return item
end

-- Keep the aisle free between each new display and the back of a bus shelter.
local function addOnApron(cell,b,kind,u)
    local w,d = unpack(Local[kind] or Scenes[kind])
    local half = w/2
    local wall = b.z+b.facing*b.d/2
    local gap = setback(b,kind)
    local x,z = b.x+u,wall+b.facing*(d/2+gap)
    local slope = Walk.slope(Profile.wall-d/2-gap)
    if abs(Walk.lift(x-half,z)-slope)>0.001 or abs(Walk.lift(x+half,z)-slope)>0.001 then return end
    for _,box in ipairs(cell.solids) do
        if abs(x-box.x)<half+box.w/2+0.35 and abs(wall+b.facing*aisle-box.z)<box.d/2+0.35 then return end
    end
    add(cell,b,kind,u)
end

-- Match each scene to the assigned tenant and keep the loading door clear.
function Furniture.dress(cell)
    for _,b in ipairs(cell.houses) do
        if b.frontage then
            local seed = math.floor(b.frontage.seed/19)
            local kind = Scenes.choose(b,seed)
            if kind then
                local side = seed%2==0 and 1 or -1
                -- Keep the newspaper delivery with the dispensers beyond the bus shelter.
                if b.club and kind=="newspapers" then side = -side end
                addOnApron(cell,b,kind,side*(b.w<24 and 4.65 or 8.95+seed%5*0.52))
            end
        end
        local u = Planting.offset(b)
        if u then addOnApron(cell,b,"trough",u) end
    end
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
        Yard.populate(cell,b,sign,add)
        if b.w > 24 then
            add(cell,b,b.seed%3 == 0 and "hydrant" or "bike",-sign*6.65)
        end
        curb(cell,b,Furniture.acrossShutter)
    end
    avenue(cell)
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
        if not item.fallen and (detail < 2 or item.h > 2) then
            local k = Frame.new(g,cell,item,detail)
            item.model.draw(k,item)
            if detail==0 and item.y==0 then Planting.yard(k,item) end
        end
    end
    alley(g,cell,detail)
    if detail == 0 then
        wear(Frame.new(g,cell,{x=cell.x,y=0,z=cell.z,yaw=0},detail),cell)
    end
end

return Furniture
