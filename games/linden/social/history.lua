-- Past calls of every figure, those to a hotline under its number. They belong to its phone like the contact book and
-- survive the end of a session.
local History = {most = 64}
History.__index = History

local function add(self, owner, entry)
    local list = self.lists[owner] or {}
    self.lists[owner], self.serial = list, math.max(self.serial, entry.id)
    list[#list + 1] = entry
    return #list > History.most and table.remove(list, 1) or nil
end

function History.new(database)
    local self = setmetatable({database = database, lists = {}, serial = 0}, History)
    for _, row in ipairs(database and database:read([[SELECT id, owner, number, outgoing, missed, seconds,
        extract(epoch FROM ended_at) FROM calls ORDER BY id]]) or {}) do
        add(self, row[2], {id = tonumber(row[1]), number = row[3], out = row[4] == "t", missed = row[5] == "t",
                           seconds = tonumber(row[6]), at = tonumber(row[7])})
    end
    return self
end

-- Keep a finished call. Nobody spoke if the seconds are negative. The oldest call makes room.
function History:keep(owner, number, out, missed, seconds)
    local entry = {id = self.serial + 1, number = number, out = out, missed = missed, seconds = seconds, at = clock.unix()}
    local old = add(self, owner, entry)
    if self.database then
        self.database:write([[INSERT INTO calls (id, owner, number, outgoing, missed, seconds, ended_at)
            VALUES ($1, $2, $3, $4, $5, $6, to_timestamp($7)) ON CONFLICT DO NOTHING]],
            entry.id, owner, number, out and "t" or "f", missed and "t" or "f", seconds, ("%.0f"):format(entry.at))
        if old then self.database:write("DELETE FROM calls WHERE id = $1", old.id) end
    end
    return entry
end

function History.describe(entry)
    return ("%s %d %d %d %d"):format(entry.number, entry.out and 1 or 0, entry.missed and 1 or 0, entry.seconds,
        math.max(0, math.floor(clock.unix() - entry.at)))
end

-- The whole list as one message, the oldest call first.
function History:message(owner)
    local rows = {"calls"}
    for _, entry in ipairs(self.lists[owner] or {}) do rows[#rows + 1] = History.describe(entry) end
    return table.concat(rows, "\n")
end

-- The database already removed the calls together with the number.
function History:purge(owner)
    self.lists[owner] = nil
end

return History
