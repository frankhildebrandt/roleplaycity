-- Every use of the tools with name and time. Nothing ever removes an entry, the menu shows the latest ones.
local Wire = require("games.linden.records.wire")
local Journal = {most = 60}
Journal.__index = Journal

function Journal.new(database)
    local self = setmetatable({database = database, list = {}, serial = 0}, Journal)
    for _, row in ipairs(database and database:read([[SELECT id, extract(epoch FROM at), name, deed FROM (SELECT * FROM
        gamemaster_log ORDER BY id DESC LIMIT ]] .. Journal.most .. ") AS latest ORDER BY id") or {}) do
        self.serial = tonumber(row[1])
        self.list[#self.list + 1] = {at = tonumber(row[2]), name = row[3], deed = row[4]}
    end
    return self
end

-- Somebody who plays a guest role is listed with the own name.
function Journal:add(player, deed)
    local own = player.guest or player
    local entry = {at = clock.unix(), name = own.characterName or own.name, deed = deed}
    self.serial = self.serial + 1
    self.list[#self.list + 1] = entry
    if #self.list > Journal.most then table.remove(self.list, 1) end
    if self.database then
        self.database:write([[INSERT INTO gamemaster_log (id, at, account, name, deed)
            VALUES ($1, to_timestamp($2), $3, $4, $5) ON CONFLICT DO NOTHING]],
            self.serial, ("%.0f"):format(entry.at), own.name, entry.name, deed)
    end
end

-- The latest entry comes first.
function Journal:rows()
    local rows = {}
    for i = #self.list, 1, -1 do
        local entry = self.list[i]
        rows[#rows + 1] = Wire.row(("%.0f"):format(entry.at), entry.name, entry.deed)
    end
    return rows
end

return Journal
