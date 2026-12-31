-- Who did what with the files of a department. The oldest entries make room.
local Journal = {most = 2000, page = 100}
Journal.__index = Journal

function Journal.new(database)
    local self = setmetatable({database = database, lists = {{}, {}}, serial = 0}, Journal)
    for _, row in ipairs(database and database:read(
        "SELECT id, department, name, action, subject, extract(epoch FROM at) FROM record_log ORDER BY id") or {}) do
        local id = tonumber(row[1])
        table.insert(self.lists[tonumber(row[2])],
            {id = id, name = row[3], action = row[4], subject = row[5], at = tonumber(row[6])})
        self.serial = id
    end
    return self
end

function Journal:add(department, name, action, subject)
    local list = self.lists[department]
    self.serial = self.serial + 1
    local entry = {id = self.serial, name = name, action = action, subject = subject, at = clock.unix()}
    list[#list + 1] = entry
    local old = #list > Journal.most and table.remove(list, 1)
    if not self.database then return end
    self.database:write([[INSERT INTO record_log (id, department, name, action, subject, at)
        VALUES ($1, $2, $3, $4, $5, to_timestamp($6)) ON CONFLICT DO NOTHING]],
        entry.id, department, name, action, subject, ("%.0f"):format(entry.at))
    if old then self.database:write("DELETE FROM record_log WHERE id = $1", old.id) end
end

return Journal
