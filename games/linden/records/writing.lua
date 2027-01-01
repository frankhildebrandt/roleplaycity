-- Requests that create, change or delete something. Every part of a message is checked before it is kept.
local Kinds = require("games.linden.records.kinds")
local Wire = require("games.linden.records.wire")
local Text = require("games.linden.social.text")
local Desk = require("games.linden.records.desk")
local Lookup = require("games.linden.records.lookup")
local Registration = require("games.linden.vehicles.registration")
local Writing = {}

local function known(self)
    return function(number) return self.directory.numbers[number] ~= nil end
end

local function one_of(words)
    return function(word)
        for _, other in ipairs(words) do if other == word then return true end end
        return false
    end
end

-- Check every part of a submitted record. Returns the parts, or nothing.
local function parse(self, player, data)
    local lines = Wire.split(data, "\n")
    local head = Wire.split(table.remove(lines, 1), "\t")
    local id, revision, name, private, subject, plate, tags, people, links = unpack(head)
    local form, department = Kinds.forms[name], player.unit.department
    local title = table.remove(lines, 1)
    if #head ~= 9 or not form or (form.department or department) ~= department then return end
    if not title or not Text.valid(title, Kinds.title) or #lines ~= #form.fields then return end
    for i, value in ipairs(lines) do
        if not Wire.optional(value, Kinds.field) then return end
        lines[i] = Text.trim(value) or ""
    end
    if subject ~= "" and not self.directory.numbers[subject] or subject == "" and Kinds[form.kind].subject then return end
    if plate ~= "" and not Registration.valid(plate) then return end
    tags = Wire.list(tags, Kinds.tags, one_of(Kinds.words[department]))
    people = Wire.list(people, Kinds.people, known(self))
    links = Wire.list(links, Kinds.links, function(link)
        return link:match("^%d+$") and link ~= id and Desk.find(self, player, link) ~= nil
    end)
    if not tags or not people or not links then return end
    for i, link in ipairs(links) do links[i] = tonumber(link) end
    return {id = tonumber(id), revision = tonumber(revision), form = name, kind = form.kind, private = private == "1",
            subject = subject ~= "" and subject or nil, plate = plate, tags = table.concat(tags, ","), people = people,
            links = links, title = Text.trim(title), values = lines}
end

-- A new warrant or notice is news for everybody else who may read it.
local function announce(self, player, record)
    for _, other in pairs(self.sim.players) do
        if other ~= player and other.unit and Desk.readable(other, record) then
            Desk.answer(self, other, "news", Wire.row(record.kind, record.title))
        end
    end
end

-- Links to records that the editor cannot see stay, because the tablet does not show them.
local function hidden(self, player, record, links)
    for _, link in ipairs(record.links) do
        if not Desk.find(self, player, link) then links[#links + 1] = link end
    end
end

function Writing.save(self, player, data)
    local draft = parse(self, player, data)
    if not draft then return "invalid" end
    local record, now = nil, clock.unix()
    if draft.id and draft.id > 0 then
        record = Desk.find(self, player, draft.id)
        if not record or record.form ~= draft.form then return "gone" end
        if record.writer ~= player.number and not Desk.may(player, draft.kind == "notice" and "notice" or "edit") then return "rights" end
        if record.revision ~= draft.revision then return "changed" end
        hidden(self, player, record, draft.links)
    elseif draft.kind == "notice" and not Desk.may(player, "notice") then return "rights" end
    local fresh = not record
    record = record or {department = player.unit.department, kind = draft.kind, form = draft.form, state = 1, at = now,
                        writer = player.number, author = Desk.called(player), revision = 0}
    for _, field in ipairs({"private", "subject", "plate", "tags", "people", "links", "title", "values"}) do
        record[field] = draft[field]
    end
    record.revision, record.changed, record.editor = record.revision + 1, now, Desk.called(player)
    self.store:keep(record)
    Desk.note(self, player, fresh and "angelegt" or "geändert", Kinds[record.kind].one .. " " .. record.id .. " · " .. record.title)
    Desk.answer(self, player, "saved", record.id)
    Desk.refresh(self, record.department, record.kind)
    if fresh and (record.kind == "warrant" or record.kind == "notice") then announce(self, player, record) end
end

function Writing.mark(self, player, data)
    local id, state = data:match("^(%d+) ([12])$")
    local record = Desk.find(self, player, id)
    if not record then return "gone" end
    if not Kinds[record.kind].states then return "invalid" end
    record.state, record.revision = tonumber(state), record.revision + 1
    record.changed, record.editor = clock.unix(), Desk.called(player)
    self.store:keep(record)
    Desk.note(self, player, Kinds[record.kind].states[record.state], Kinds[record.kind].one .. " " .. id .. " · " .. record.title)
    Desk.refresh(self, record.department, record.kind)
    return Lookup.read(self, player, id)
end

function Writing.delete(self, player, id)
    local record = Desk.find(self, player, id)
    if not record then return "gone" end
    if not Desk.may(player, "delete") and not (record.kind == "notice" and Desk.may(player, "notice")) then return "rights" end
    self.store:remove(record)
    Desk.note(self, player, "gelöscht", Kinds[record.kind].one .. " " .. record.id .. " · " .. record.title)
    Desk.answer(self, player, "deleted", record.id)
    Desk.refresh(self, record.department, record.kind)
end

function Writing.note(self, player, data)
    local number, marks, notes = data:match("^(%d+)\t([^\t]*)\t([^\t]*)$")
    local entry, department = self.directory.numbers[number], player.unit.department
    if not entry or not Wire.optional(notes, Kinds.notes) then return "invalid" end
    marks = Wire.list(marks, Kinds.tags, one_of(Kinds.marks[department]))
    if not marks then return "invalid" end
    self.store:note(department, number, table.concat(marks, ","), Text.trim(notes) or "")
    Desk.note(self, player, "ergänzt", "Person " .. entry.name)
    return Lookup.person(self, player, number)
end

return Writing
