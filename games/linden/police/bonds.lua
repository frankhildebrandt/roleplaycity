-- Who wears cuffs or an ankle monitor. Both belong to the figure: they stay on across a disconnect and a restart, whether
-- or not the police is around. The monitor knows a place and a radius and raises the alarm outside of it.
local Combat = require("games.linden.combat")
local Economy = require("games.linden.economy.service")
local Record = require("games.linden.economy.record")
local Shift = require("games.linden.jobs.shift")
local empty = require("games.linden.police.hands")
local Bonds = {guard = 15, slack = 0.95, pause = 60 * 60}
Bonds.__index = Bonds

function Bonds.new(exchange, database)
    local self = setmetatable({exchange = exchange, sim = exchange.sim, database = database, kept = {}}, Bonds)
    for _, row in ipairs(database and database:read(
        "SELECT person, cuffs, radius, x, z, place, officer, extract(epoch FROM at) FROM restraints") or {}) do
        local radius = tonumber(row[3])
        self.kept[row[1]] = {
            cuffs = row[2] ~= "0" and tonumber(row[2]) or nil,
            zone = radius > 0 and {radius = radius, x = tonumber(row[4]), z = tonumber(row[5]), place = row[6], officer = row[7],
                                   at = tonumber(row[8])} or nil,
        }
    end
    return self
end

local function write(self, sql, ...)
    if self.database then self.database:write(sql, ...) end
end

local function keep(self, number, cuffs, zone)
    if not number then return end
    if not cuffs and not zone then
        self.kept[number] = nil
        return write(self, "DELETE FROM restraints WHERE person = $1", number)
    end
    self.kept[number] = {cuffs = cuffs, zone = zone}
    local z = zone or {radius = 0, x = 0, z = 0, place = "", officer = "", at = 0}
    write(self, [[INSERT INTO restraints (person, cuffs, radius, x, z, place, officer, at)
        VALUES ($1, $2, $3, $4, $5, $6, $7, to_timestamp($8)) ON CONFLICT (person) DO UPDATE SET cuffs = excluded.cuffs,
        radius = excluded.radius, x = excluded.x, z = excluded.z, place = excluded.place, officer = excluded.officer, at = excluded.at]],
        number, cuffs or 0, z.radius, z.x, z.z, z.place, z.officer, ("%.0f"):format(z.at))
end

function Bonds.officer(player)
    return Shift.may(player, "arrest") and not player.state.cuffs and player.economy.rest == 0
end

-- Put away what the hands hold. If it cannot be saved, everything stays where it is.
local function clear(self, player)
    local before = Record.encode(player.economy)
    local draft = Record.decode(before)
    empty(draft)
    if Record.encode(draft) ~= before then Economy.book(self.exchange, player, draft) end
end

-- Cuffed hands let go of everything: weapon, load, goods, phone, the running call and an open bag on the ground. This runs
-- again whenever the person returns, and then finds nothing left to do.
local function disarm(self, player)
    local state = player.state
    Combat.holster(player)
    if state.carry and self.sim.world.props then self.sim.world.props:leave(player) end
    if state.activity ~= 3 and state.activity ~= 4 then state.activity, state.remaining = nil, nil end
    state.wave, state.emote, player.dance = 0, nil, nil
    self.exchange.calls:finish(player, "offline")
    state.device, player.device, player.opened = nil, nil, nil
    clear(self, player)
end

function Bonds:cuff(player, kind)
    if kind then disarm(self, player) end
    player.state.cuffs = kind
    keep(self, player.number, kind, self:zone(player.number))
end

-- The area somebody has to stay in, if they wear a monitor.
function Bonds:zone(number)
    return self.kept[number] and self.kept[number].zone
end

-- Put the monitor on with this spot as the middle, or take it off without a zone.
function Bonds:watch(player, zone)
    player.state.monitor = zone and 1 or nil
    keep(self, player.number, player.state.cuffs, zone)
end

-- Another radius around the same place, also while the person is away.
function Bonds:widen(number, radius, officer)
    local kept = self.kept[number]
    local old = kept.zone
    keep(self, number, kept.cuffs, {radius = radius, x = old.x, z = old.z, place = old.place, officer = officer, at = clock.unix()})
end

function Bonds:join(player)
    local kept = self.kept[player.number]
    if not kept then return end
    if kept.cuffs then disarm(self, player) end
    player.state.cuffs, player.state.monitor = kept.cuffs, kept.zone and 1 or nil
end

-- The database removes the bonds of a figure that starts over by itself.
function Bonds:purge(number)
    self.kept[number] = nil
end

-- Whoever just stands at the border does not trigger one alarm after the other.
local function outside(state, place, zone)
    local limit = state.monitor == 2 and zone.radius * Bonds.slack or zone.radius
    return (place.x - zone.x)^2 + (place.z - zone.z)^2 > limit^2
end

local function check(self, player, place, zone)
    local state = player.state
    local away = outside(state, place, zone)
    if away == (state.monitor == 2) then return end
    state.monitor = away and 2 or 1
    self.exchange.send(player.id, "police told " .. (away and "alarm" or "inside"))
    if away and self.sim.tick >= (zone.quiet or 0) then
        zone.quiet = self.sim.tick + Bonds.pause
        self.exchange.records.journal:add(1, "Fußfessel", "Alarm", ("%s · verlässt %d m um %s"):format(
            player.characterName or player.name, zone.radius, zone.place))
    end
end

-- Look after everybody with a monitor and list them for the officers. Somebody hidden officially still stands where the
-- figure disappeared.
function Bonds:update()
    local rows = {}
    for _, player in pairs(self.sim.players) do
        local zone = player.created and player.state.monitor and self:zone(player.number)
        if zone then
            local place = player.hidden and player.flight or player
            check(self, player, place, zone)
            rows[#rows + 1] = ("%d\t%d\t%d\t%d\t%d\t%d\t%d\t%s"):format(player.id, player.state.monitor, place.x, place.z,
                zone.x, zone.z, zone.radius, player.characterName or player.name)
        end
    end
    table.sort(rows)
    return rows
end

-- Somebody in cuffs stays in the car while the police is around. Otherwise they get out by themselves.
function Bonds:guarded(player)
    if not player.state.cuffs then return false end
    for _, other in pairs(self.sim.players) do
        if other ~= player and Bonds.officer(other)
            and (other.x - player.x)^2 + (other.z - player.z)^2 < Bonds.guard^2 then return true end
    end
    return false
end

return Bonds
