-- Cable ties and ropes around the hands. They count as cuffs behind the back for everything the hands could do, but not
-- for the police. They stay on across a disconnect and a restart and come off by themselves after a fixed time, which goes
-- on while the person is away.
local Ties = {last = 10 * 60, goods = {"ziptie", "rope"}}
Ties.__index = Ties

function Ties.new(exchange, database)
    local self = setmetatable({exchange = exchange, sim = exchange.sim, database = database, kept = {}}, Ties)
    for _, row in ipairs(database and database:read("SELECT person, kind, extract(epoch FROM loose) FROM ties") or {}) do
        self.kept[row[1]] = {kind = tonumber(row[2]), loose = tonumber(row[3])}
    end
    return self
end

local function write(self, sql, ...)
    if self.database then self.database:write(sql, ...) end
end

local function forget(self, number)
    self.kept[number] = nil
    write(self, "DELETE FROM ties WHERE person = $1", number)
end

-- "kind" names the article in the list above.
function Ties:bind(player, kind)
    self.exchange.police.bonds:disarm(player)
    player.state.cuffs, player.state.tie = 2, kind
    self.kept[player.number] = {kind = kind, loose = clock.unix() + Ties.last}
    write(self, [[INSERT INTO ties (person, kind, loose) VALUES ($1, $2, to_timestamp($3))
        ON CONFLICT (person) DO UPDATE SET kind = excluded.kind, loose = excluded.loose]],
        player.number, kind, ("%.0f"):format(self.kept[player.number].loose))
end

-- Open the tie. What is left of it lies on the ground.
function Ties:free(player)
    local state = player.state
    self.exchange.police.traces:add("tie", Ties.goods[state.tie], player.x, player.z, state.floor or 0)
    state.cuffs, state.tie = nil, nil
    forget(self, player.number)
end

function Ties:join(player)
    local kept = self.kept[player.number]
    if not kept then return end
    if kept.loose <= clock.unix() or player.state.cuffs then return forget(self, player.number) end
    self.exchange.police.bonds:disarm(player)
    player.state.cuffs, player.state.tie = 2, kept.kind
end

-- The database removes the tie of a figure that starts over by itself.
function Ties:purge(number)
    self.kept[number] = nil
end

-- Returns everybody whose tie has just come off by itself.
function Ties:update()
    local free = {}
    for _, player in pairs(self.sim.players) do
        local kept = player.state.tie and self.kept[player.number]
        if kept and kept.loose <= clock.unix() then
            self:free(player)
            free[#free + 1] = player
        end
    end
    return free
end

return Ties
