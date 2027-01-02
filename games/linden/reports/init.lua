-- What the team can read later about deaths, attacks and things that changed hands. An error in a report never reaches the
-- game: it lands in the log of the server and the game goes on.
local Faults = require("engine.faults")
local Goods = require("games.linden.economy.goods")
local Incidents = require("games.linden.reports.incidents")
local items = require("games.linden.reports.packages")
local Scene = require("games.linden.reports.scene")
local Reports = {}
Reports.__index = Reports

-- The server adds the journal to the exchange once it runs behind a gateway.
function Reports.new(exchange)
    local self = setmetatable({exchange = exchange, sim = exchange.sim}, Reports)
    self.incidents = Incidents.new(self.sim, function(event) exchange.journal:post(event) end)
    return self
end

local actions = {}

-- One person hit another one with a weapon. Call it before the wound, so that a collapse knows who caused it.
function actions.attack(self, by, of, weapon)
    local means, distance = Goods[weapon.id].name, Scene.distance(self.sim.world, by, of)
    by.fight, of.fight = self.sim.tick, self.sim.tick
    of.harm = {by = Scene.person(by, distance), means = means, blow = self.incidents:add(by, of, means, distance)}
end

-- A vehicle knocked somebody over. Without a driver nobody can be named.
function actions.runover(self, car, of)
    local by = self.sim.players[car.driver]
    if not by then return end
    local speed = math.max(math.abs(car.speed or 0), math.sqrt((car.vx or 0)^2 + (car.vz or 0)^2)) * 3.6
    self.incidents:add(by, of, car.spec.name, Scene.distance(self.sim.world, by, of), speed)
end

local function fall(self, kind, player, cause)
    local harm = player.faint and player.faint.cause == "wound" and player.harm or nil
    local event = {kind = kind, person = Scene.person(player), reason = cause, means = harm and harm.means,
                   culprit = harm and harm.by}
    self.exchange.journal:post(Scene.at(self.sim, player, event))
    return harm
end

function actions.collapse(self, player, cause)
    local harm = fall(self, "collapse", player, cause)
    if harm then harm.blow.down = true end
end

-- The final death of a figure: "consent" of its player, or "wound" under the permadeath flag.
function actions.death(self, player, cause)
    fall(self, "death", player, cause)
end

-- Things the server has really moved between two people, or an attempt that moved nothing.
--   deed    "robbery" or "slip"
--   by, of  the person who robs or slips something, and the other one
--   taken   packages that went from "of" to "by"
--   given   packages that went from "by" to "of"
--   failed  the reason why nothing came of it
function actions.transfer(self, case)
    self.exchange.journal:post(Scene.at(self.sim, case.of, {
        kind = "transfer", deed = case.deed, culprit = Scene.person(case.by), person = Scene.person(case.of),
        taken = items(case.taken), given = items(case.given), reason = case.failed,
    }))
end

function actions.update(self) self.incidents:update() end
function actions.flush(self) self.incidents:update(true) end

for name, action in pairs(actions) do
    Reports[name] = function(self, ...)
        if not self.exchange.journal then return end
        local ok, trace = xpcall(action, Faults.trace, self, ...)
        if not ok then Faults.write(trace) end
    end
end

return Reports
