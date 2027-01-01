local address = require("games.linden.klint.oldtown.addresses")
local anchor = require("games.linden.klint.oldtown.anchor")
local berths = require("games.linden.klint.oldtown.berths")
local Plan = require("games.linden.klint.plan")
local Parcels = require("games.linden.klint.oldtown.parcels")
local Shops = require("games.linden.klint.oldtown.shops")
local floor = math.floor

-- Measure lots along the whole lane, independent of the sampling of each bend.
local function path(points)
    local edges, length = {}, 0
    for i = 2, #points do
        local a,b = points[i-1],points[i]
        local dx,dz = b.x-a.x,b.z-a.z
        local size = math.sqrt(dx*dx+dz*dz)
        if size > 0 then
            edges[#edges+1] = {a=a, dx=dx/size, dz=dz/size, start=length, finish=length+size}
            length = length+size
        end
    end
    local i = 1
    return length, function(at)
        while edges[i].finish < at and i < #edges do i = i+1 end
        local e = edges[i]
        return e.a.x+(at-e.start)*e.dx,e.a.z+(at-e.start)*e.dz
    end
end

local Homes = require("games.linden.klint.breakers.homes")
local cleared = require("games.linden.klint.saltlight.site").cleared
local Lots = require("games.linden.klint.breakers.lots")

-- Keep the loading door on the street and extend the seaward end of the shed.
local function parcel(index,lane,seed,x,z,w,c,s)
    local sparse = lane.style=="residential"
    local setback = sparse and 9+seed%6 or 6.14+floor(seed/11)%8*0.13
    local depth = 14 + floor(seed/31)%8
    local store = lane.style == "quay" or lane.style == "loft"
    local dock = store and Plan.shore(x-29*s,z-29*c) < 10
    local function try(d,width)
        local off = setback+d/2
        local b = Parcels.box(x-s*off,z-c*off,width or w,d,c,s)
        if Parcels.clear(index,b) then return b end
    end
    local b
    if dock then
        for d = 29, depth+1, -2 do
            b = try(d)
            if b then break end
        end
    end
    b = b or try(depth) or try(11)
    if not b and not sparse and w>11 then b = try(12,w*0.79) or try(9,8.5) end
    if not b then return end
    b.kind, b.seed, b.style = "block", seed, lane.style
    local base = lane.style=="quay" and 3 or lane.style=="loft" and 4 or 5
    b.floors = base+floor(seed/17)%4
    if sparse then b.setback = setback end
    b.h = 3.95+(b.floors-1)*3.1
    Parcels.reserve(index,b)
    return b
end

local function frontage(index,lane,sign,houses)
    local length, sample = path(lane.points)
    local a = lane.points[1]
    local seed = floor(a.x*47+a.z*113+sign*199)%65521
    local at,number = 2+seed%5,sign==1 and 1 or 2
    while at+9 <= length do
        seed = (seed*173+1879)%65521
        local w = math.min(length-at,9.4+seed%13*0.61)
        local x,z = sample(at)
        local u,v = sample(at+w)
        local dx,dz = u-x,v-z
        local span = math.sqrt(dx*dx+dz*dz)
        if span >= w*0.93 then
            local b = parcel(index,lane,seed,(x+u)/2,(z+v)/2,w,sign*dx/span,-sign*dz/span)
            local address = number.." "..lane.name
            if b and not cleared[address] then
                b.address = address
                if b.setback then Homes.assign(b,number) end
                houses[#houses+1] = b
            end
        end
        local gap = lane.style=="residential" and 9+seed%11 or (seed%9 == 0 and 3.8 or 0.53)
        at,number = at+w+gap,number+2
    end
end

local function courtyard(index,b)
    if b.wharf or b.home then return end
    local function try(w,d)
        local v = -b.d/2-d/2-3.74
        local box = Parcels.box(b.x+v*b.sin,b.z+v*b.cos,w,d,b.cos,b.sin)
        if Parcels.clear(index,box) then return box end
    end
    local rear = try(b.w,14) or try(9.4,10)
    if rear then
        rear.kind, rear.seed, rear.style = "block", b.seed+541, b.style
        rear.floors = math.max(3,b.floors-b.seed%3)
        rear.h = 3.95+(rear.floors-1)*3.1
    elseif b.seed%4 == 0 then
        rear = try(5.8,4.2)
        if rear then rear.h, rear.seed, rear.shed = 3.4,b.seed,true end
    end
    if rear then
        rear.address = b.address.." Rear"
        Parcels.reserve(index,rear)
    end
    return rear
end

return function()
    local houses, index = {}, Parcels.index()
    anchor(index,houses)
    local shop = 1
    for _, lane in ipairs(Plan.lanes) do
        local first = #houses+1
        for sign = -1, 1, 2 do frontage(index,lane,sign,houses) end
        if lane.shops and first <= #houses and Shops[shop] then
            local number = first+math.floor((#houses-first)*0.3)
            houses[number].shop = Shops[shop]
            shop = shop+1
        end
    end
    Homes.ridge(index,houses)
    Homes.estate(index,houses)
    berths(index,houses)
    for i = 1, #houses do
        local rear = courtyard(index,houses[i])
        if rear then houses[#houses+1] = rear end
    end
    Lots.assign(index,houses)
    for _,b in ipairs(houses) do address(b) end
    return houses
end
