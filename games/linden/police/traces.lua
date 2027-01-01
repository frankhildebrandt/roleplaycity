-- What a fight leaves on the ground: casings of every shot and blood of every wound. Only the police sees them, and only
-- from close by. They fade after half an hour of police work. With nobody on duty they wait, also across a restart.
local Shift = require("games.linden.jobs.shift")
local Traces = {ticks = 30 * 60 * 60, pause = 30, most = 240, sight = 25, reach = 2, merge = 1.2, rows = 40}
Traces.__index = Traces

-- `clock` counts the ticks with an officer on duty.
function Traces.new(sim, send, database)
    local self = setmetatable({sim = sim, send = send, database = database, list = {}, serial = 0, clock = 0}, Traces)
    for _, row in ipairs(database and database:read("SELECT id, kind, mark, x, z, floor, amount FROM traces ORDER BY id") or {}) do
        self.serial = tonumber(row[1])
        self.list[#self.list + 1] = {id = self.serial, kind = row[2], mark = row[3], x = tonumber(row[4]), z = tonumber(row[5]),
                                     floor = tonumber(row[6]), amount = tonumber(row[7]), tick = 0}
    end
    return self
end

local function write(self, sql, ...)
    if self.database then self.database:write(sql, ...) end
end

local function remove(self, index)
    local trace = table.remove(self.list, index)
    write(self, "DELETE FROM traces WHERE id = $1", trace.id)
    return trace
end

-- Several marks of the same origin in one spot become a single find.
function Traces:add(kind, mark, x, z, floor)
    for _, trace in ipairs(self.list) do
        if trace.kind == kind and trace.mark == mark and trace.floor == floor
            and (trace.x - x)^2 + (trace.z - z)^2 < Traces.merge^2 then
            trace.amount, trace.tick = trace.amount + 1, self.clock
            write(self, "UPDATE traces SET amount = $2 WHERE id = $1", trace.id, trace.amount)
            return trace
        end
    end
    self.serial = self.serial + 1
    local trace = {id = self.serial, kind = kind, mark = mark, x = x, z = z, floor = floor, amount = 1, tick = self.clock}
    self.list[#self.list + 1] = trace
    write(self, [[INSERT INTO traces (id, kind, mark, x, z, floor, amount) VALUES ($1, $2, $3, $4, $5, $6, $7)
        ON CONFLICT DO NOTHING]], trace.id, kind, mark, ("%.2f"):format(x), ("%.2f"):format(z), floor, 1)
    if #self.list > Traces.most then remove(self, 1) end
    return trace
end

-- A casing flies to the right of the shooter.
function Traces:casing(player, serial)
    if player.state.depth then return end
    local c, s = math.cos(player.yaw), math.sin(player.yaw)
    self:add("casing", serial, player.x + 0.55 * c, player.z - 0.55 * s, player.state.floor or 0)
end

function Traces:blood(player)
    if player.number and not player.state.depth then self:add("blood", player.number, player.x, player.z, player.state.floor or 0) end
end

local function near(self, player, range)
    local list = {}
    for _, trace in ipairs(self.list) do
        local d = (trace.x - player.x)^2 + (trace.z - player.z)^2
        if trace.floor == (player.state.floor or 0) and d < range * range then list[#list + 1] = {d = d, trace = trace} end
    end
    table.sort(list, function(a, b) return a.d < b.d or a.d == b.d and a.trace.id < b.trace.id end)
    return list
end

function Traces:collect(player)
    local found = near(self, player, Traces.reach)[1]
    if not found then return end
    for i, trace in ipairs(self.list) do if trace == found.trace then return remove(self, i) end end
end

-- The blood of a figure that starts over belongs to nobody any more.
function Traces:purge(number)
    for i = #self.list, 1, -1 do
        if self.list[i].kind == "blood" and self.list[i].mark == number then remove(self, i) end
    end
end

local function age(self)
    local officer = false
    for _, player in pairs(self.sim.players) do officer = officer or Shift.may(player, "arrest") end
    if not officer then return end
    self.clock = self.clock + Traces.pause
    for i = #self.list, 1, -1 do
        if self.clock - self.list[i].tick > Traces.ticks then remove(self, i) end
    end
end

-- Everybody on duty only hears about changes in their own surroundings.
function Traces:update()
    age(self)
    for _, player in pairs(self.sim.players) do
        local rows = {}
        if Shift.may(player, "arrest") then
            for i, found in ipairs(near(self, player, Traces.sight)) do
                if i > Traces.rows then break end
                local trace = found.trace
                rows[i] = ("%d %s %.1f %.1f"):format(trace.id, trace.kind, trace.x, trace.z)
            end
            table.sort(rows)
        end
        local message = table.concat(rows, "\n")
        if message ~= (player.traces or "") then
            player.traces = message
            self.send(player.id, "police traces\n" .. message)
        end
    end
end

return Traces
