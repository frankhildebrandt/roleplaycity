-- Requests that only read: lists, single records and persons.
local Kinds = require("games.linden.records.kinds")
local Wire = require("games.linden.records.wire")
local Desk = require("games.linden.records.desk")
local Lookup = {}
local limits = {rows = 60, tickets = 20, back = 20}

local function matches(index, query)
    for word in query:gmatch("%S+") do if not index:find(word, 1, true) then return false end end
    return true
end

function Lookup.list(self, player, data)
    local kind, query = data:match("^(%l+) ?(.*)$")
    if not Kinds[kind] or not Wire.optional(query, Kinds.title) then return "invalid" end
    local found, total, words = {}, 0, Wire.fold(query)
    for i = #self.store.list, 1, -1 do
        local record = self.store.list[i]
        if record.kind == kind and Desk.readable(player, record) and matches(record.index, words) then
            total = total + 1
            if #found < limits.rows then found[#found + 1] = Desk.summary(self, record) end
        end
    end
    Desk.rows(self, player, "list", Wire.row(kind, total, query), found)
end

function Lookup.read(self, player, id)
    local record = Desk.find(self, player, id)
    if not record then return "gone" end
    local people, links, back = {}, {}, {}
    for _, number in ipairs(record.people) do people[#people + 1] = number .. ":" .. self.directory:called(number) end
    for _, other in ipairs(self.store.list) do
        local linked = false
        for _, link in ipairs(record.links) do linked = linked or link == other.id end
        local mentioned = false
        for _, link in ipairs(other.links) do mentioned = mentioned or link == record.id end
        if (linked or mentioned and #back < limits.back) and Desk.readable(player, other) then
            table.insert(linked and links or back, other.id .. ":" .. other.title)
        end
    end
    local subject = record.subject and record.subject .. ":" .. self.directory:called(record.subject) or ""
    local change = record.writer == player.number or Desk.may(player, record.kind == "notice" and "notice" or "edit")
    Desk.answer(self, player, "record", Wire.row(record.id, record.kind, record.form, record.state, record.private and 1 or 0,
        record.revision, Desk.age(record.at), Desk.age(record.changed), change and 1 or 0, record.author, record.editor, subject,
        record.plate, record.tags), record.title, table.concat(people, "\t"), table.concat(links, "\t"),
        table.concat(back, "\t"), unpack(record.values))
end

-- Open warrants by person, so that lists can warn without searching every time.
local function wanted(self, player)
    local people = {}
    for _, record in ipairs(self.store.list) do
        if record.kind == "warrant" and record.state == 1 and record.subject and Desk.readable(player, record) then
            people[record.subject] = true
        end
    end
    return people
end

function Lookup.people(self, player, query)
    if not Wire.optional(query, Kinds.title) then return "invalid" end
    local department, words = player.unit.department, Wire.fold(query)
    local search, list = wanted(self, player), {}
    for number, entry in pairs(self.directory.numbers) do
        local person = self.store:person(department, number)
        if entry.name ~= "" and matches(Wire.fold(entry.name .. " " .. number .. " " .. person.marks), words) then
            list[#list + 1] = {number = number, name = entry.name, marks = person.marks}
        end
    end
    table.sort(list, function(a, b) return a.name == b.name and a.number < b.number or a.name < b.name end)
    local found = {}
    for i = 1, math.min(#list, limits.rows) do
        found[i] = Wire.row(list[i].number, search[list[i].number] and 1 or 0, list[i].marks, list[i].name)
    end
    Desk.rows(self, player, "people", Wire.row(#list, query), found)
end

local function concerns(record, number)
    if record.subject == number then return true end
    for _, person in ipairs(record.people) do if person == number then return true end end
    return false
end

function Lookup.person(self, player, number)
    local entry = self.directory.numbers[number]
    if not entry then return "gone" end
    local department, found = player.unit.department, {}
    local person = self.store:person(department, number)
    if department == 1 then
        for i, other in ipairs(self.tickets:of(number)) do
            if i > limits.tickets then break end
            found[i] = "ticket\t" .. Desk.ticket(self, other)
        end
    end
    for i = #self.store.list, 1, -1 do
        local record = self.store.list[i]
        if #found >= limits.rows then break end
        if Desk.readable(player, record) and concerns(record, number) then found[#found + 1] = "record\t" .. Desk.summary(self, record) end
    end
    local head = Wire.row(number, wanted(self, player)[number] and 1 or 0, person.marks, entry.name)
    Desk.rows(self, player, "person", head .. "\n" .. person.notes, found)
end

return Lookup
