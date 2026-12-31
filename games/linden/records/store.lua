-- All records and notes about persons. Memory is the truth of a running server, the database keeps it for the next run.
local Wire = require("games.linden.records.wire")
local Store = {}
Store.__index = Store

local function numbers(list)
    return "{" .. table.concat(list, ",") .. "}"
end

local function index(self, record)
    local parts = {record.title, record.plate, record.tags, record.author, table.concat(record.values, " ")}
    for _, number in ipairs(record.people) do parts[#parts + 1] = self.directory:called(number) end
    if record.subject then parts[#parts + 1] = self.directory:called(record.subject) end
    record.index = Wire.fold(table.concat(parts, " "))
end

local function add(self, record)
    self.records[record.id] = record
    self.list[#self.list + 1] = record
    self.serial = math.max(self.serial, record.id)
end

local function load(self, database)
    for _, row in ipairs(database:read([[SELECT id, department, kind, form, title, body, state, private, coalesce(subject::text, ''),
        plate, tags, writer, author, editor, revision, extract(epoch FROM created_at), extract(epoch FROM changed_at)
        FROM records ORDER BY id]])) do
        add(self, {id = tonumber(row[1]), department = tonumber(row[2]), kind = row[3], form = row[4], title = row[5],
                   values = Wire.split(row[6], "\n"), state = tonumber(row[7]), private = row[8] == "t",
                   subject = row[9] ~= "" and row[9] or nil, plate = row[10], tags = row[11], writer = row[12],
                   author = row[13], editor = row[14], revision = tonumber(row[15]), at = tonumber(row[16]),
                   changed = tonumber(row[17]), people = {}, links = {}})
    end
    for _, row in ipairs(database:read("SELECT record, person FROM record_people ORDER BY person")) do
        table.insert(self.records[tonumber(row[1])].people, row[2])
    end
    for _, row in ipairs(database:read("SELECT record, other FROM record_links ORDER BY other")) do
        table.insert(self.records[tonumber(row[1])].links, tonumber(row[2]))
    end
    for _, row in ipairs(database:read("SELECT department, person, marks, notes FROM persons")) do
        self.persons[tonumber(row[1])][row[2]] = {marks = row[3], notes = row[4]}
    end
    for _, record in ipairs(self.list) do index(self, record) end
end

function Store.new(directory, database)
    local self = setmetatable({directory = directory, database = database, records = {}, list = {}, serial = 0,
                               persons = {{}, {}}}, Store)
    if database then load(self, database) end
    return self
end

function Store:write(sql, ...)
    if self.database then self.database:write(sql, ...) end
end

-- Keep a new or changed record. Its lists replace the previous ones.
function Store:keep(record)
    if not record.id then
        record.id = self.serial + 1
        add(self, record)
    end
    index(self, record)
    self:write([[INSERT INTO records (id, department, kind, form, title, body, state, private, subject, plate, tags, writer,
        author, editor, revision, created_at, changed_at) VALUES ($1, $2, $3, $4, $5, $6, $7, $8, nullif($9, '')::integer,
        $10, $11, $12, $13, $14, $15, to_timestamp($16), to_timestamp($17))
        ON CONFLICT (id) DO UPDATE SET title = excluded.title, body = excluded.body, state = excluded.state,
        private = excluded.private, subject = excluded.subject, plate = excluded.plate, tags = excluded.tags,
        editor = excluded.editor, revision = excluded.revision, changed_at = excluded.changed_at]],
        record.id, record.department, record.kind, record.form, record.title, table.concat(record.values, "\n"), record.state,
        record.private and "t" or "f", record.subject or "", record.plate, record.tags, record.writer, record.author,
        record.editor, record.revision, ("%.0f"):format(record.at), ("%.0f"):format(record.changed))
    for column, list in pairs({people = record.people, links = record.links}) do
        local name = column == "people" and "person" or "other"
        self:write(("DELETE FROM record_%s WHERE record = $1 AND %s <> ALL ($2::bigint[])"):format(column, name),
            record.id, numbers(list))
        self:write(("INSERT INTO record_%s (record, %s) SELECT $1, unnest($2::bigint[]) ON CONFLICT DO NOTHING")
            :format(column, name), record.id, numbers(list))
    end
end

local function drop(list, value)
    for i = #list, 1, -1 do if list[i] == value then table.remove(list, i) end end
end

-- The database removes the links and people of a record by itself.
function Store:remove(record)
    self.records[record.id] = nil
    drop(self.list, record)
    for _, other in ipairs(self.list) do drop(other.links, record.id) end
    self:write("DELETE FROM records WHERE id = $1", record.id)
end

function Store:person(department, number)
    return self.persons[department][number] or {marks = "", notes = ""}
end

function Store:note(department, number, marks, notes)
    self.persons[department][number] = {marks = marks, notes = notes}
    self:write([[INSERT INTO persons (department, person, marks, notes) VALUES ($1, $2, $3, $4)
        ON CONFLICT (department, person) DO UPDATE SET marks = excluded.marks, notes = excluded.notes]],
        department, number, marks, notes)
end

-- The figure behind this number started over. Whatever is about it goes, other records only lose the name.
function Store:purge(number)
    for i = #self.list, 1, -1 do
        local record = self.list[i]
        if record.subject == number then self:remove(record) else drop(record.people, number) end
    end
    for _, persons in ipairs(self.persons) do persons[number] = nil end
end

return Store
