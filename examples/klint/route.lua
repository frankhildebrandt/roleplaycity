local Atlas = require("games.linden.island.atlas")
local Pace = require("tests.pace")
local Routes = require("games.linden.klint.transit.routes")
local Route = {}
Route.__index = Route

function Route.new(sim, player)
    return setmetatable({sim = sim, player = player}, Route)
end

-- Walk every leg through the simulation, including crowds and automatic doors.
function Route:walk(x, z)
    local sim, p = self.sim, self.player
    for _ = 1, Pace.ticks(x - p.x, z - p.z, true) do
        local dx, dz = x - p.x, z - p.z
        local d = math.sqrt(dx*dx + dz*dz)
        if d < 0.055 then
            sim:input(p, nil)
            return sim:step()
        end
        sim:input(p, {x = dx/d, z = dz/d, run = true})
        sim:step()
    end
    error(("%s kommt bei %.2f / %.2f nicht weiter."):format(p.name, p.x, p.z))
end

function Route:use(verb)
    local sim, p = self.sim, self.player
    assert(sim.game.interaction(sim.world, p, sim.players) == verb, verb)
    assert(sim:action(p, "use"), verb)
end

function Route:cafe()
    self:walk(0, 2.6)
    self:walk(0, -1.55)
    self:walk(self.player.id == 1 and -4.61 or -2.89, -1.55)
    self:use("sit")
    assert(self.player.seatObject.shape.id == "bugholzstuhl")
end

function Route:cafeCounter()
    self:use("stand")
    self:walk(0, -1.55)
    self:walk(0, -6.2)
end

-- Follow the footpath around the ticket queue to the land side of the barrier.
function Route:ferry()
    assert(self.sim:action(self.player, "travel:sued"))
    self:walk(430, 3575)
    self:walk(430, 3584)
    self:walk(432, 3589)
    self:walk(434.6, 3589)
    self:walk(434.6, 3601)
    self:walk(432, 3606)
    self:walk(432, 3649)
    self:use("ferry")
    local pier = Routes.stops.pier
    self:walk(408, pier.z)
    self:walk(pier.x + 1.8, pier.z + (self.player.id == 1 and 0.7 or -0.7))
    assert(Routes.near(self.player) == pier)
end

function Route:bus(line, stop)
    assert(self.sim:action(self.player, "bus:" .. line .. ":" .. stop), stop)
    assert(Routes.near(self.player) == Routes.lines[line].stops[stop], stop)
end

function Route:aftercut()
    self:bus(5, "park")
    local door = Atlas.targets.aftercut.origin
    self:walk(318, Routes.stops.park.z)
    self:walk(318, door.z + 1.5)
    self:walk(door.x, door.z + 1.5)
end

-- Return to the park, then cross behind the parked buses at Central.
function Route:change(line)
    local park = Routes.stops.park
    self:walk(318, Atlas.targets.aftercut.origin.z + 1.5)
    self:walk(318, park.z)
    self:walk(319.8, park.z + (self.player.id == 1 and -0.9 or 0.9))
    self:bus(5, "central")
    local stop = Routes.lines[line].stops.central
    self:walk(Routes.lines[5].stops.central.x, 12014)
    self:walk(stop.x, 12014)
    self:walk(stop.x, stop.z)
    if line == 2 then return self:bus(2, "crown") end
    self:bus(3, "slate")
    self:walk(-198, 11790.5)
    self:walk(-256.5, 11790.5)
    self:walk(-256.5, 11872.5)
end

local stools = {
    aftercut = {{-2.72, -4.2}, {-2.72, -5.4}},
    velvetfinch = {{-2.67, -12.88}, {-4.05, -12.88}},
    rubyrooms = {{-2.2, -1.94}, {-2.2, -3.2}},
}

function Route:bar(id)
    local site = Atlas.targets[id]
    local o, seat = site.origin, stools[id][self.player.id]
    self:walk(o.x, o.z + 2)
    self:walk(o.x, o.z - 1.6)
    assert(self.sim.world.open[o.door] and self.sim.game.location(self.sim.world, self.player) == site.name)
    self:walk(o.x, o.z + seat[2])
    self:walk(o.x + seat[1], o.z + seat[2])
    self:use("sit")
    assert(self.player.seatObject.shape.id == "kneipe_barhocker")
end

function Route:dance(id)
    local o, p = Atlas.targets[id].origin, self.player
    self:use("stand")
    self:walk(o.x, p.z)
    self:walk(o.x, o.z - 10)
    self:walk(o.x + (p.id == 1 and 0.85 or -0.85), o.z - 10)
    assert(self.sim:action(p, "emote:" .. require("games.linden.gestures.dance").id))
end

function Route:leave(id)
    local o = Atlas.targets[id].origin
    assert(self.player.dance)
    self:walk(o.x, o.z - 10)
    assert(not self.player.dance)
    self:walk(o.x, o.z + 1.5)
    if id ~= "aftercut" then self:walk(o.x + (self.player.id == 1 and -1 or 1), o.z + 1.5) end
end

return Route
