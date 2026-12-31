-- All records of one kind with a search over everything they contain. While editing, the same list links records.
local Kinds = require("games.linden.records.kinds")
local Field = require("games.linden.devices.field")
local Text = require("games.linden.social.text")
local Widgets = require("games.linden.devices.widgets")
local Draft = require("games.linden.devices.files.draft")
local Parts = require("games.linden.devices.files.parts")
local List = {patient = true}

function List.request(page)
    return "list " .. page.kind .. " " .. (Text.trim(page.search and page.search.value or "") or "")
end

function List.place(page) return "list " .. page.kind end

local kinds = {"report", "case", "warrant", "journal"}

local function choices(c)
    local chips = {}
    for i, kind in ipairs(kinds) do
        if Kinds[kind].departments[c.department] then
            chips[#chips + 1] = {label = Kinds[kind].name, id = "kind " .. i, on = c.page.kind == kind}
        end
    end
    return chips
end

function List.draw(ui, a, c)
    local page, kind = c.page, Kinds[c.page.kind]
    page.search = page.search or Field.new(Kinds.title)
    local top, w = a.y, a.w
    if page.pick then top = Parts.chips(ui, choices(c), a.x, top, a.w) + 2
    else
        w = a.w - 150
        ui:button("@new", "Neu anlegen", a.x + a.w - 140, a.y, 140, 40)
    end
    top = Parts.field(ui, c, "search", page.search, a.x, top, w, 1, kind.name .. " durchsuchen") + 8
    local list = {x = a.x, y = top, w = a.w, h = a.y + a.h - top}
    if not c.data then return Parts.loading(ui, list) end
    if #c.data.rows == 0 then return Parts.empty(ui, list, "Nichts gefunden", "Hier liegen die Einträge deiner Dienststelle.") end
    Widgets.list(ui, c.hud, c.data.rows, top, a.y + a.h - 6, 58, function(...) Parts.record(ui, ...) end, a.x, a.w)
    Parts.more(ui, a, c.data)
end

function List.press(verb, value, c)
    local page = c.page
    if verb == "search" then page.focus = page.search
    elseif verb == "new" then c:write(Draft.new(Kinds.choices(page.kind, c.department)[1]))
    elseif verb == "kind" then page.kind, c.hud.scroll = kinds[tonumber(value)] or page.kind, 0
    elseif verb == "read" and page.pick and c.data then
        for _, record in ipairs(c.data.rows) do
            if record.id == tonumber(value) then
                page.pick(record)
                return c:back()
            end
        end
    end
end

return List
