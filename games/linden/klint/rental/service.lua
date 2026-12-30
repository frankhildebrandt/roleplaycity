local Locations = require("games.linden.klint.rental.locations")
local Fleet = require("games.linden.admin.fleet")
local Collision = require("games.linden.vehicles.collision")
local models = require("games.linden.vehicles.catalog")
local Money = require("games.linden.economy.money")
local Tariff = require("games.linden.klint.rental.tariff")
local Rental = {}

-- Check the whole parked footprint, including pedestrians and reserved exits.
local function clear(world,bay,kind)
    local car = {spec=models[kind],x=bay.x,z=bay.z,y=world:height(bay.x,bay.z),yaw=0}
    if Collision.blocked(world.vehicles,car,car.x,car.y,car.z,0) then return end
    for _,other in pairs(world.players or {}) do
        local spot = other.standing
        if spot and Collision.pedestrian({car},spot.x,spot.z,0.4) then return end
    end
    return car
end

function Rental.release(world,p)
    local car = p.rental
    if not car then return end
    world.vehicles:clear(car)
    Fleet.remove(world.vehicles,car)
    world.vehicles.changed = true
    p.rental = nil
end

local bays = {"first","second","third"}

-- Reserve neither money nor a vehicle until a free bay and a valid contract exist.
local function rent(sim,p,kind,draft,commit)
    local world = sim.world
    local id = Fleet.available(world.vehicles,nil,kind)
    if not id then return "sold" end
    for i,bay in ipairs(Locations.pickup) do
        local pose = clear(world,bay,kind)
        if pose then
            if not commit(sim,p,draft) then return "error" end
            local car = Fleet.add(world.vehicles,id,pose)
            p.rental,car.keeper = car,p
            world.vehicles.changed = true
            return bays[i]
        end
    end
    return "full"
end

-- A disconnect removes the temporary car. The saved lease can be settled at any
-- Conway point or reissued at Ironhook without charging day one a second time.
local function finish(sim,p,station,draft,commit,quote)
    local car = p.rental
    if not draft.lease then return "none" end
    if car and (car.keeper~=p or car.driver or not Locations.parked(car,station)) then return "park" end
    local bill = Tariff.bill(draft.lease,math.floor(clock.unix()))
    if quote~=tostring(bill.credit) then return "changed" end
    draft.bank, draft.lease = draft.bank+bill.credit,nil
    if draft.bank<0 then return "funds" end
    if not Money.valid(draft.bank) then return "limit" end
    if not commit(sim,p,draft) then return "error" end
    Rental.release(sim.world,p)
    return "returned"
end

function Rental.request(sim,p,action,draft,commit)
    local station = Locations.terminal(p)
    if not station or p.state.depth or draft.rest>0 then return "far" end
    local credit = action:match("^rent return (%-?%d+)$")
    if credit then return finish(sim,p,station,draft,commit,credit) end
    if station~=Locations.desk then return "far" end
    if p.rental then return "active" end
    if draft.lease then
        if action~="rent resume" then return "active" end
        return rent(sim,p,draft.lease.kind,draft,commit)
    end
    local kind,quote = action:match("^rent ([234]) (%d+)$")
    if not kind then return "invalid" end
    kind = tonumber(kind)
    local rate = Tariff.rate(kind)
    local cost = rate.deposit+rate.daily
    if quote~=tostring(cost) then return "changed" end
    if draft.bank<cost then return "funds" end
    draft.bank = draft.bank-cost
    draft.lease = {kind=kind,start=math.floor(clock.unix()),meters=0}
    return rent(sim,p,kind,draft,commit)
end

return Rental
