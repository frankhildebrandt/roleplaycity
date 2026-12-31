-- Marks and the lasting note about a person.
local Kinds = require("games.linden.records.kinds")
local Text = require("games.linden.social.text")
local Widgets = require("games.linden.devices.widgets")
local Draft = require("games.linden.devices.files.draft")
local Parts = require("games.linden.devices.files.parts")
local Note = {}

function Note.draw(ui, a, c)
    local page = c.page
    ui:text(page.person, a.x, a.y + 14, 22, ui.theme.ink, a.w, nil, "bold")
    local chips = Draft.toggles(Kinds.marks[c.department], page.marks, "mark")
    local top = Parts.chips(ui, chips, a.x, a.y + 38, a.w) + 6
    local rows = math.floor((a.y + a.h - top - 80) / 22)
    local y = Parts.field(ui, c, "text", page.text, a.x, top, a.w, rows, "Was sollen die anderen über diese Person wissen?") + 10
    Widgets.quiet(ui, "@cancel", "Abbrechen", a.x, y, (a.w - 10) / 2, 40)
    ui:button("@save", "Speichern", a.x + (a.w + 10) / 2, y, (a.w - 10) / 2, 40)
end

local function save(c)
    local page, marks = c.page, {}
    for _, name in ipairs(Kinds.marks[c.department]) do if page.marks[name] then marks[#marks + 1] = name end end
    c:send(("note %s\t%s\t%s"):format(page.number, table.concat(marks, ","), Text.trim(page.text.value) or ""))
    c:back()
end

function Note.press(verb, value, c)
    if verb == "text" then c.page.focus = c.page.text
    elseif verb == "mark" then
        local name = Kinds.marks[c.department][tonumber(value)]
        c.page.marks[name] = not c.page.marks[name] or nil
    elseif verb == "save" then save(c)
    elseif verb == "cancel" then c:back() end
end

return Note
