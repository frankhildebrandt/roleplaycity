-- One record with everybody and everything that belongs to it.
local Kinds = require("games.linden.records.kinds")
local Widgets = require("games.linden.devices.widgets")
local Wire = require("games.linden.records.wire")
local Draft = require("games.linden.devices.files.draft")
local Parts = require("games.linden.devices.files.parts")
local Record = {}

function Record.request(page) return "read " .. page.id end
function Record.place() return "record" end

local function buttons(ui, c, a)
    local record, x = c.data, a.x + a.w
    local function add(id, label, w)
        x = x - w
        Widgets.quiet(ui, "@" .. id, label, x, a.y, w, 34)
        x = x - 8
    end
    if record.mine then add("edit", "Bearbeiten", 104) end
    local states = Kinds[record.kind].states
    if states then add("mark", record.state == 1 and "Abschließen" or "Wieder öffnen", 122) end
    if c:may("delete") or record.kind == "notice" and c:may("notice") then
        x = x - 86
        Parts.confirm(ui, c, "delete", "Löschen", x, a.y, 86, 34)
        x = x - 8
    end
    return x - a.x
end

local function labels(ui, record)
    local chips = {Parts.state(record)}
    if record.private then chips[#chips + 1] = {label = "Vertraulich", color = ui.theme.danger} end
    if record.plate ~= "" then chips[#chips + 1] = {label = record.plate, on = true} end
    for _, tag in ipairs(record.tags ~= "" and Wire.split(record.tags, ",") or {}) do chips[#chips + 1] = {label = tag} end
    return chips
end

local function links(ui, title, verb, list, x, y, w)
    if #list == 0 then return y end
    Parts.title(ui, title, x, y + 8, w)
    local chips = {}
    for i, entry in ipairs(list) do chips[i] = {label = entry.name, id = verb .. " " .. entry.id} end
    return Parts.chips(ui, chips, x, y + 20, w) + 4
end

function Record.draw(ui, a, c)
    local record = c.data
    if not record then return Parts.loading(ui, a) end
    local form = Kinds.forms[record.form]
    ui:text(form.name .. " " .. record.id, a.x, a.y + 17, 15, ui.theme.soft, buttons(ui, c, a), nil, "bold")
    ui:text(record.title, a.x, a.y + 54, 23, ui.theme.ink, a.w, nil, "bold")
    local written = record.author .. "  ·  " .. Widgets.age(record.at)
    if record.revision > 1 then written = written .. "  ·  zuletzt " .. record.editor .. ", " .. Widgets.age(record.changed) end
    ui:text(written, a.x, a.y + 78, 15, ui.theme.soft, a.w)
    local area = {x = a.x, y = a.y + 94, w = a.w, h = a.h - 94}
    Parts.scroll(ui, area, c, function(y)
        y = Parts.chips(ui, labels(ui, record), a.x, y, a.w) + 2
        for i, name in ipairs(form.fields) do
            if record.values[i] ~= "" then
                Parts.title(ui, name, a.x, y + 8, a.w)
                y = Parts.wrapped(ui, record.values[i], a.x, y + 20, a.w - 6, 17) + 10
            end
        end
        y = links(ui, "Betrifft", "person", {record.subject}, a.x, y, a.w)
        y = links(ui, "Beteiligt", "person", record.people, a.x, y, a.w)
        y = links(ui, "Gehört zu", "read", record.links, a.x, y, a.w)
        return links(ui, "Erwähnt in", "read", record.back, a.x, y, a.w)
    end)
end

function Record.press(verb, _, c, action)
    local record = c.data
    if not record or record.id ~= c.page.id then return end
    if verb == "edit" and record.mine then c:write(Draft.from(record))
    elseif verb == "mark" then c:send(("mark %d %d"):format(record.id, 3 - record.state))
    elseif verb == "delete" and c:sure(action) then c:send("delete " .. record.id) end
end

return Record
