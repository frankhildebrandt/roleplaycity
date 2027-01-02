local Fine = require("games.linden.klint.fine")
local Projects = require("games.linden.klint.projects")
local Retail = require("games.linden.klint.houses.retail")
local Gutters = require("games.linden.klint.gutters")
local Bridges = require("games.linden.klint.bridges")
local Street = require("games.linden.klint.streets")
local Freight = require("games.linden.klint.freight")
local Lanes = require("games.linden.klint.lanes")
local Old = require("games.linden.klint.oldtown")
local Gardens = require("games.linden.klint.breakers.gardens")
local District = require("games.linden.klint.towers.district")
local Infill = require("games.linden.klint.infill")
local Waterfront = require("games.linden.klint.waterfront")
local Plan = require("games.linden.klint.plan")
local Park = require("games.linden.klint.park")
local Walk = require("games.linden.klint.sidewalk")
local Addresses = require("games.linden.klint.houses.addresses")
local Flanks = require("games.linden.klint.houses.flanks")
local Houses = require("games.linden.klint.houses")
local Blades = require("games.linden.klint.houses.blades")
local Furniture = require("games.linden.klint.furniture")
local Trees = require("games.linden.klint.trees")
local Highway = require("games.linden.klint.expressway")
local Arcade = require("games.linden.klint.arcade")
local Nightlife = require("games.linden.klint.nightlife")
local Shipyard = require("games.linden.klint.shipyard")
local Construction = require("games.linden.klint.construction")
local Guide = require("games.linden.klint.expressway.guide")
local Terminal = require("games.linden.klint.airport.terminal")
local Airfield = require("games.linden.klint.airport.airfield")
local Transit = require("games.linden.klint.transit")
local KCPD = require("games.linden.klint.kcpd")
local quarters = require("games.linden.klint.quarters")
local HouseLamps = require("games.linden.klint.houses.lamps")
local OldLamps = require("games.linden.klint.oldtown.lamps")
local Hoists = require("games.linden.klint.motors.highside.hoists")
local board = require("games.linden.klint.rooftops.boards")
local City = {}
Projects.load()

-- The skyline takes the lamps without these closed floors.
function City.slabs(renderer, cell)
    Projects.slabs(renderer,cell)
    KCPD.slabs(renderer,cell)
end

function City.lights(renderer, cell, power)
    Projects.lights(renderer,cell,power)
    KCPD.lights(renderer,cell,power)
    for _,b in ipairs(cell.oldtown or {}) do
        if b.interior then b.interior.lights(renderer) end
    end
    Transit.lights(renderer,cell,power)
    Freight.lights(renderer,cell,power)
    Shipyard.lights(renderer,cell,power)
    Retail.lights(renderer,cell)
    Terminal.lights(renderer,cell,power)
    Airfield.lights(renderer,cell,power)
    Nightlife.lights(renderer,cell,power)
    Highway.lights(renderer,cell,power)
    Arcade.lights(renderer,cell,power)
    Street.lights(renderer,cell,power)
    Furniture.lights(renderer,cell,power)
    Construction.lights(renderer,cell,power)
    Lanes.lights(renderer,cell,power)
    HouseLamps.lights(renderer,cell,power)
    OldLamps.lights(renderer,cell,power)
end
local heights = {
    quay = {17, 16}, loft = {18, 19}, tenement = {21, 17}, mill = {9, 15},
    estate = {30, 36}, finance = {53, 97}, luxury = {26, 42},
}

-- Assign each shop to a single street address, independent of tile loading order.
local addresses = {
    [11592] = {[240]=1, [384]=2},
    [11784] = {[-240]=1, [-144]=2, [-96]=3, [144]=1, [528]=1},
    [11880] = {[240]=2, [576]=2, [912]=1, [1008]=2},
    [12072] = {[-192]=1, [-96]=2},
    [12168] = {[960]=3},
    [12360] = {[336]=1, [432]=2},
}

local function build(cell, x, width, seed, shop)
    local style, facing = cell.style, cell.sz
    local band = heights[style]
    local h = band[1] + seed % (band[2]+1)
    if style == "finance" and cell.x == 384 and cell.z == 12336 then h = 175 end
    local d = 29 + math.floor(seed/19)%6
    local z = cell.z + facing*(13-d/2)
    -- Set back the facades along the auxiliary lanes, keeping the rear walls in place.
    if cell.z==11664 and (x==283 or x==341 or x==475 or x==533)
        or cell.z==12192 and (x==149 or x==187 or x==341) then
        d,z = d-6,z-facing*3
    end
    if cell.fuel then d,z,h = 11,cell.z-17.5,math.min(h,24) end
    local b = {kind="block", x=x, y=0, z=z, w=width, d=d, h=h, seed=seed, style=style, facing=facing, shop=shop}
    Construction.assign(cell,b)
    cell.houses[#cell.houses+1] = b
    Retail.fit(cell,b)
end

-- Claim the final footprint after the ramp and infill setbacks have been applied.
local function finish(cell,b)
    Addresses.assign(b)
    if Projects.claim(b) then
        -- A club keeps its street unless another project replaces the whole block.
        if b.club then
            cell.clubHouse = b
            return
        end
        cell.rebuilt = cell.rebuilt or not b.homes or b.community ~= nil
        return
    end
    if not b.store then cell.solids[#cell.solids+1] = b end
    if b.style ~= "mill" or b.seed%3 == 0 then return end
    cell.plumes[#cell.plumes+1] = {x=b.x-b.facing*b.w/4,y=b.h+15.4+b.seed%17,
        z=b.z-b.facing*b.d/4,color=0xa9a8a6,power=0.62,width=2.4}
end

local function district(cell)
    local x, z = cell.x, cell.z
    cell.klint, cell.buildings, cell.plots, cell.houses = true, {}, {}, {}
    Old.populate(cell)
    Gardens.populate(cell)
    Lanes.populate(cell)
    Bridges.populate(cell)
    cell.name, cell.style = Plan.district(x,z)
    Street.populate(cell)
    if not Plan.block(x,z) then
        Infill.populate(cell)
        Waterfront.populate(cell)
        local crossing = Plan.deck(x,z-24) or Plan.deck(x,z+24)
        if crossing then cell.name = crossing.name
        elseif Plan.shore(x,z) < 0 then cell.name = "Klint · Reede" end
        cell.style = nil
        return
    end
    if KCPD.lot(x,z) then return end
    if Transit.lot(cell) then return end
    if cell.style == "park" then return Park.populate(cell) end
    if Plan.freightLot(x,z) then return Freight.populate(cell) end
    local row = cell.sz == -1 and addresses[z-24]
    local shop = row and row[x] and Houses.shops[cell.style][row[x]]
    local seed = cell.variant
    local start = x - cell.sx*5
    local cx = x<408 and -168 or 984
    local offset = x-cx
    local ramp = offset==24 and z>=11808 and z<=12096 or offset==-24 and z>=11808 and z<=12048
    local edge = z<11780 and 11780 or z>12076 and 12076
    local sign = x<408 and 1 or -1
    if cell.fuel then
        build(cell,start-8,20,seed)
        return finish(cell,cell.houses[1])
    elseif edge and offset*sign>0 and offset*sign<=96 and math.abs(z-edge)<92 then
        local u,v = math.abs(offset)-92,math.abs(z-edge)
        if u*u+v*v < 57^2 then
            build(cell,start,32,seed,shop)
        elseif math.abs(offset)==24 and v<30 then
            build(cell,x+sign*10,20,seed,shop)
        elseif v>60 and math.abs(offset)==72 then
            build(cell,start,26,seed,shop)
            local house = cell.houses[1]
            house.d,house.z = 18,z+(z<edge and 1 or -1)*10
        end
    elseif ramp and cell.style=="tenement" and offset<0 then
        build(cell,x-14,11.9,seed,shop)
        build(cell,x-3,10,seed+67)
    elseif ramp then
        build(cell,x+(offset>0 and 8 or -8),20,seed,shop)
    elseif z==12192 and (x==384 or x==432 or x==480) then
        build(cell,start,32,seed,shop)
        local house = cell.houses[1]
        house.d,house.z = 20,z+10
    elseif z==11616 and math.abs(x-408)==24 then
        build(cell,x+(x>408 and 9 or -9),22,seed,shop)
    elseif z==11664 and math.abs(x-408)==24 then
        build(cell,x+(x>408 and 15 or -15),14,seed,shop)
        local house = cell.houses[1]
        house.d,house.z = 14,z-14
    elseif cell.style == "tenement" or (cell.style == "loft" and seed%3 ~= 0) then
        build(cell, start-9, 17.9, seed, shop)
        build(cell, start+9, 17.9, seed+67)
    else
        local w = 34 + seed%3
        build(cell, start, w, seed, shop)
    end
    for _,b in ipairs(cell.houses) do finish(cell,b) end
    Flanks.assign(cell)
    if not cell.rebuilt then
        Furniture.populate(cell)
    elseif cell.grit then
        for i,b in ipairs(cell.solids) do
            if b==cell.grit then table.remove(cell.solids,i) break end
        end
        cell.grit = nil
    end
end

function City.populate(cell)
    district(cell)
    for _,b in ipairs(cell.houses) do
        if b.style == "finance" then b.look = District.design(b) end
        b.board = board(b)
    end
    Blades.populate(cell)
    Transit.populate(cell)
    Terminal.populate(cell)
    Airfield.populate(cell)
    Shipyard.populate(cell)
    Nightlife.populate(cell)
    if cell.nightlife then cell.name = "Ruby Alley" end
    if cell.furniture and not cell.nightlife then Furniture.dress(cell) end
    Arcade.populate(cell)
    Highway.populate(cell)
    Guide.populate(cell)
    Hoists.populate(cell)
    -- Check crowns against the club walls in place of the old solid block.
    if not cell.rebuilt and not cell.clubHouse then Trees.populate(cell) end
    Projects.populate(cell)
    if not cell.rebuilt and cell.clubHouse then Trees.populate(cell) end
    Walk.pave(cell)
end

function City.draw(g, cell, detail)
    Projects.draw(g,cell,detail)
    quarters(g,cell,detail)
    Blades.draw(g,cell,detail)
    KCPD.draw(g,cell,detail)
    Transit.draw(g,cell,detail)
    Terminal.draw(g,cell,detail)
    Airfield.draw(g,cell,detail)
    Shipyard.draw(g,cell,detail)
    Nightlife.draw(g,cell,detail)
    Highway.draw(g,cell,detail)
    Guide.draw(g,cell,detail)
    Arcade.draw(g,cell,detail)
    if not cell.style then Waterfront.draw(g,cell,detail) end
    Old.draw(g,cell,detail)
    Lanes.draw(g,cell,detail)
    Bridges.draw(g,cell,detail)
    Trees.draw(g,cell,detail)
    Street.draw(g,cell,detail)
    Gutters.draw(g,cell,detail)
    Construction.shed(g,cell,detail)
    if cell.freight then return Freight.draw(g,cell,detail) end
    if cell.style == "park" then return Park.draw(g,cell,detail) end
    if cell.furniture and detail < 3 then Furniture.draw(g,cell,detail) end
    for _, b in ipairs(cell.houses) do
        if not b.rebuilt then
            local draw = b.levels and Construction.draw or Houses.draw
            if detail == 3 then
                draw(g,Fine(cell,b),detail)
            else
                local localHouse = setmetatable({x=b.x-cell.x, z=b.z-cell.z}, {__index=b})
                draw(g,localHouse,detail)
            end
        end
    end
end

function City.horizon(g, patch)
    for x = patch.x+24, patch.x+patch.size, 48 do
        for z = patch.z+24, patch.z+patch.size, 48 do
            local cell = {x=x, z=z, solids={}, seats={}, fine=patch.full}
            City.populate(cell)
            City.draw(g, cell, 3)
            City.lights(patch.lamps, cell, 1)
        end
    end
end

function City.label(fonts, cell, open)
    Projects.label(fonts,cell)
    Street.label(fonts,cell)
    KCPD.label(fonts,cell,open)
    Transit.label(fonts,cell)
    Terminal.label(fonts,cell)
    Guide.label(fonts,cell)
    Nightlife.label(fonts,cell)
    Arcade.label(fonts,cell)
    Lanes.label(fonts,cell)
    Old.label(fonts,cell)
    for _, b in ipairs(cell.houses) do
        if not b.rebuilt then
            if b.frontage then Addresses.label(fonts,b) end
            if b.store then Retail.label(fonts,b.store) end
            if b.shop then Houses.label(fonts,b,b.x,b.z) end
        end
    end
end

return City
