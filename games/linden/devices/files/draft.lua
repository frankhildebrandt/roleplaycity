-- A record while somebody writes it. It becomes one message for the server.
local Kinds = require("games.linden.records.kinds")
local Field = require("games.linden.devices.field")
local Text = require("games.linden.social.text")
local Wire = require("games.linden.records.wire")
local Registration = require("games.linden.vehicles.registration")
local Draft = {}

function Draft.new(form)
    local draft = {name = "edit", id = 0, revision = 0, form = form, title = Field.new(Kinds.title), values = {},
                   plate = Field.new(Registration.longest, {only = "[%w %-]"}), tags = {}, people = {}, links = {}}
    for i = 1, 3 do draft.values[i] = Field.new(Kinds.field) end
    return draft
end

function Draft.from(record)
    local draft = Draft.new(record.form)
    draft.id, draft.revision, draft.private, draft.subject = record.id, record.revision, record.private, record.subject
    draft.title.value, draft.plate.value = record.title, record.plate
    draft.people, draft.links = {unpack(record.people)}, {unpack(record.links)}
    for i, value in ipairs(record.values) do draft.values[i].value = value end
    for _, tag in ipairs(record.tags ~= "" and Wire.split(record.tags, ",") or {}) do draft.tags[tag] = true end
    return draft
end

-- Labels for a set of words, which switch on and off.
function Draft.toggles(words, chosen, verb)
    local chips = {}
    for i, word in ipairs(words) do chips[i] = {label = word, id = verb .. " " .. i, on = chosen[word]} end
    return chips
end

local function plate(draft)
    return Text.trim(draft.plate.value:upper()) or ""
end

-- What is still missing, or nothing.
function Draft.issue(draft)
    if not Text.valid(draft.title.value, Kinds.title) then return "Gib dem Eintrag einen Titel." end
    if Kinds[Kinds.forms[draft.form].kind].subject and not draft.subject then return "Wähle die Person aus." end
    if plate(draft) ~= "" and not Registration.valid(plate(draft)) then
        return "Kennzeichen sehen so aus: " .. Registration.of(7) .. "."
    end
end

local function ids(list)
    local parts = {}
    for i, entry in ipairs(list) do parts[i] = entry.id end
    return table.concat(parts, ",")
end

function Draft.message(draft, department)
    local tags, form = {}, Kinds.forms[draft.form]
    for _, word in ipairs(Kinds.words[department]) do if draft.tags[word] then tags[#tags + 1] = word end end
    local lines = {Wire.row(draft.id, draft.revision, draft.form, draft.private and 1 or 0, draft.subject and draft.subject.id or "",
        plate(draft), table.concat(tags, ","), ids(draft.people), ids(draft.links)), Text.trim(draft.title.value)}
    for i = 1, #form.fields do lines[#lines + 1] = Text.trim(draft.values[i].value) or "" end
    return "save " .. table.concat(lines, "\n")
end

return Draft
