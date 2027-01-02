local Clearance = require("games.linden.klint.homes.clearance")
local Plan = require("games.linden.klint.homes.plan")
local Pocket = require("games.linden.klint.homes.pocket")
local Units = require("games.linden.klint.homes.units")
local Openings = require("games.linden.klint.homes.openings")
local Walls = require("games.linden.klint.homes.walls")
local Building = {}
Building.__index = Building
local storeys = {
    block = require("games.linden.klint.homes.block").storey,
    gallery = require("games.linden.klint.homes.gallery").storey,
    cottage = require("games.linden.klint.homes.cottage").storey,
    villa = require("games.linden.klint.homes.villa").storey,
    residence = require("games.linden.klint.homes.residence"),
    trailer = require("games.linden.klint.homes.cottage").trailer,
    studio = require("games.linden.klint.homes.studio.tower").storey,
}

function Building:point(u,v)
    return self.x+u*self.cos+v*self.sin,self.z-u*self.sin+v*self.cos
end

function Building:locate(x,z)
    local dx,dz = x-self.x,z-self.z
    return dx*self.cos-dz*self.sin,dx*self.sin+dz*self.cos
end

-- Clear height below the next slab. Storeys served only by the lift keep the usual pitch.
function Building:ceiling(level)
    if self.clearance then return self.clearance[level] end
    local y,clear = self.heights[level],level==0 and self.hallway or self.pitch
    for other=0,self.top do
        local gap = self.heights[other]-y
        if gap>0.5 then clear = math.min(clear,gap) end
    end
    return clear-(self.slab or 0.26)
end

-- Lay out every storey once. Meshes, colliders and furniture follow only when somebody comes near.
function Building.new(b)
    setmetatable(b,Building)
    b.count,b.units,b.plans,b.arrivals,b.exterior = {},{},{},{},{}
    b.lowest,b.top = 0,#b.storeys
    for level=0,b.top do b.arrivals[level] = {} end
    for level=0,b.top do
        local spec,plan = b.storeys[level],Plan.new(level)
        storeys[spec.layout or b.layout](b,plan,spec,spec.upper)
        plan.walls = Walls.of(plan)
        Clearance.fit(plan)
        Pocket.fit(plan)
        b.plans[level] = plan
        for _,f in ipairs(plan.flights) do table.insert(b.arrivals[f.upper],f) end
    end
    Units.measure(b)
    for level=0,b.top do Openings.fit(b,b.plans[level]) end
    return b
end

return Building
