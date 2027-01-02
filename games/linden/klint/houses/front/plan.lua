local Paints = require("games.linden.klint.houses.front.paints")
local Masonry = require("games.linden.klint.houses.masonry")
local dice = require("games.linden.klint.houses.front.dice")
local decorated = require("games.linden.klint.quarters.fronts")
local Plan = {}

-- What may stand in a row of bays, as tickets in a lottery. A shop takes two bays. Grand houses carry piers and a
-- fascia between all bays, so there every unit keeps to one.
local trades = {
    tenement = {"shop","shop","shop","window","window","glassblock","bricked","service"},
    estate = {"shop","shop","window","window","window","hall","service","glassblock","louvre"},
    loft = {"shop","shop","shop","shop","window","window","service","bricked","louvre"},
    mill = {"window","window","curtain","curtain","bricked","glassblock","glassblock","service","louvre"},
    quay = {"window","window","curtain","curtain","bricked","glassblock","service","louvre","shop"},
    luxury = {"tall","tall","window","window","hall","window"},
    finance = {"tall","tall","tall","window","louvre","hall"},
}
-- Along the side street stand the back rooms: more closed bays, and no door but the service door.
local backs = {
    tenement = {"window","window","bricked","glassblock","curtain"},
    estate = {"window","window","window","bricked","louvre"},
    loft = {"window","window","curtain","bricked","glassblock"},
    mill = {"window","curtain","bricked","glassblock","louvre"},
    quay = {"window","curtain","bricked","glassblock","louvre"},
    luxury = {"window","window","window","tall","service","bricked"},
    finance = {"window","window","window","tall","tall","louvre","service","dock"},
}
local states = {"half","half","shut","shut","shut","down","down","papered"}
local once = {hall=true,service=true,dock=true}

function Plan.grand(b) return b.style=="finance" or b.style=="luxury" end
local function rough(b) return b.style=="tenement" or b.style=="estate" end

-- The bays on either side of the entrance, as far apart as the windows upstairs.
function Plan.rhythm(b)
    local loading = b.style=="mill" or b.style=="loft" or b.style=="quay"
    local gap = b.store and 7.3 or b.shop and 7 or b.style=="finance" and 4.5 or b.style=="luxury" and 3.4 or loading and 3.25 or 2
    local span = b.w/2-gap-0.32
    return gap,span,math.floor(span/2.63),loading
end

-- Studios hang their bills in the first bay on one side, under the same conditions as in houses/studios.lua.
local function billed(b)
    local p = b.style=="loft" and b.frontage
    return p and (p.kind=="nightclub" or p.kind=="publisher" or math.floor(p.seed/72)%4==0)
end

-- Furniture keeps the kerb in front of the garages clear, see Furniture.acrossShutter.
local function reserved(b,s,i)
    if rough(b) and (b.seed+i+s)%7==0 then return "garage" end
    if i==1 and s==(b.seed%2==0 and -1 or 1) and billed(b) then return "window" end
end

-- The lower braces of a studio's fire escape meet the wall where a fascia would run, see houses/landings.lua.
local function braced(b,x,w)
    if b.style~="loft" or b.seed%3~=0 then return false end
    for s=-1,1,2 do
        local at = -(b.w/2-0.12)*0.45+s*2
        if math.abs(at)>=3.25 and math.abs(at-x)<w/2+0.2 then return true end
    end
    return false
end

local function pick(roll,list,last,seen)
    for _=1,4 do
        local kind = list[roll(#list)+1]
        if kind=="window" or kind~=last and not (once[kind] and seen[kind]) then return kind end
    end
    return "window"
end

-- The outermost shop front ends before the downpipe.
local function shop(roll,b,x,pitch,s,outer)
    local fronts,bands,canvas = Paints.fronts,Paints.bands,Paints.canvas
    local state = states[roll(#states)+1]
    return {kind="shop",x=x,w=2*pitch-(outer and 0.5 or 0.36),state=state,
        entry=(roll(3)-1)*s,paint=fronts[roll(#fronts)+1],band=bands[roll(#bands)+1],
        tile=Paints.tiles[roll(#Paints.tiles)+1],curtain=Paints.curtain[roll(#Paints.curtain)+1],
        awning=state~="down" and roll(5)<2 and canvas[roll(#canvas)+1],seed=roll(9973)}
end

local function row(roll,b,s,gap,pitch,count,seen)
    local units,i,last,plain = {},1,nil,b.shop or b.store or decorated[b.address]
    while i<=count do
        local x = s*(gap+(i-0.5)*pitch)
        local kind = reserved(b,s,i) or plain and "window" or pick(roll,trades[b.style],last,seen)
        local wide = kind=="shop" and i<count and not reserved(b,s,i+1) and not braced(b,x+s*pitch/2,2*pitch)
        if wide then
            units[#units+1] = shop(roll,b,x+s*pitch/2-(i+1==count and s*0.07 or 0),pitch,s,i+1==count)
        else
            if kind=="shop" then kind = "curtain" end
            if kind=="curtain" and braced(b,x,pitch) then kind = "window" end
            units[#units+1] = {kind=kind,x=x,w=pitch,index=i,side=s,seed=roll(9973),
                curtain=Paints.curtain[roll(#Paints.curtain)+1],paint=Paints.doors[roll(#Paints.doors)+1]}
        end
        seen[kind],last,i = true,kind,i+(wide and 2 or 1)
    end
    return units
end

-- Closed bays along the side street, by their number in houses/ends.lua. The second one keeps its steel door there.
-- Houses with a shop or a decoration of their own keep all their windows.
local function flank(roll,b,units)
    local art = b.style=="loft" and (b.seed+b.flank)%3~=0
    if art or b.store then return end
    if b.shop or decorated[b.address] then return {} end
    local bays,last,list,seen = {},nil,backs[b.style],{}
    for i=1,math.floor(b.d/3.2) do
        local kind = (Plan.grand(b) or i~=2) and pick(roll,list,last,seen) or "window"
        seen[kind] = true
        if kind~="window" then
            bays[i] = {kind=kind,seed=roll(9973),curtain=Paints.curtain[roll(#Paints.curtain)+1],
                paint=Paints.doors[roll(#Paints.doors)+1]}
        end
        last = kind
    end
    for _,u in ipairs(units) do
        if u.kind=="shop" and b.flank*u.x+u.w/2>b.w/2-1 then bays[1] = {kind="shop",shop=u,seed=u.seed} end
    end
    return bays
end

local closed = {shop=true,curtain=true,garage=true,hall=true,service=true,tall=true}

-- Whether the patched stretch of wall from houses/patches.lua lies behind one of these units.
function Plan.covers(plan,b)
    local side = b.seed%2==0 and 1 or -1
    local near,far = b.w/2-3.4,b.w/2-0.9
    for _,u in ipairs(plan.units) do
        if closed[u.kind] and side*u.x+u.w/2>near and side*u.x-u.w/2<far then return true end
    end
    return false
end

-- The plaster of the housing blocks never stays bare at knee height.
local function dado(roll,b)
    if roll(9)>3 and b.style~="estate" then return end
    local base = Masonry.scheme(b).base
    return {color=base-base%0x1000000+Paints.dado[roll(#Paints.dado)+1],top=1.02+roll(5)*0.11}
end

-- Every distance draws the same plan. The paint alone reaches the horizon.
function Plan.of(b)
    local roll = dice(b.seed)
    local plan,walls = {},Paints.walls[b.style]
    local plain = b.shop or b.store or decorated[b.address]
    if walls and not plain and roll(9)<4 then plan.paint = walls[roll(#walls)+1] end
    plan.dado = walls and not b.shop and not b.store and dado(roll,b)
    local gap,span,count,loading = Plan.rhythm(b)
    plan.gap,plan.count,plan.pitch,plan.loading = gap,count,count>0 and span/count or 0,loading
    plan.units = {}
    if count>0 then
        local seen = {}
        for s=-1,1,2 do
            for _,u in ipairs(row(roll,b,s,gap,plan.pitch,count,seen)) do plan.units[#plan.units+1] = u end
        end
    end
    plan.bays = b.flank and flank(roll,b,plan.units)
    return plan
end

return Plan
