-- Twenty notes on this computer. Nobody else can read them and the server never sees them.
local Field = require("games.linden.devices.field")
local Memory = require("games.linden.devices.memory")
local Text = require("games.linden.social.text")
local Widgets = require("games.linden.devices.widgets")
local Notes = {title = "Marlow Notes", label = "Marlow", kind = "Notizen", icon = "spines", color = 0xe8c5a1, ink = 0x493436,
               limit = 1000}

local function sheet(hud)
    return hud:sheet("notes")
end

-- Closing the phone in the middle of a sentence keeps it.
local function keep(hud)
    local state = sheet(hud)
    if state.slot and not hud.memory:write(state.slot, state.text.value) then state.failed = true end
end

function Notes.open(_, hud)
    local state = sheet(hud)
    state.slot, state.text, state.failed = nil, nil, nil
end

Notes.leave = keep

function Notes.back(hud)
    return sheet(hud).slot and "notes" or "home"
end

function Notes.field(hud) return sheet(hud).text end

local function overview(ui, hud, state)
    local x, w = Widgets.column(ui)
    local list, free = {}, nil
    for slot = 1, Memory.notes do
        if hud.memory:note(slot) ~= "" then list[#list + 1] = slot else free = free or slot end
    end
    if free then ui:button("@note " .. free, "Neue Notiz", x, 97, w, 42) end
    if state.failed then ui:text("Speichern fehlgeschlagen", ui.w / 2, 152, 15, ui.theme.danger, w, "center") end
    if #list == 0 then return Widgets.empty(ui, "Noch keine Notizen", "Sie bleiben auf diesem Computer.", 220) end
    Widgets.list(ui, hud, list, 164, ui.h - 40, 58, function(slot, left, y, width)
        Widgets.row(ui, "@note " .. slot, left, y, width, 58)
        local lines = Text.wrap(Text.short(hud.memory:note(slot), 120), ui.fonts.body, 17, width - 24)
        ui:text(lines[1] or "Leer", left + 8, y + 19, 17, ui.theme.ink, width - 16, nil, "bold")
        ui:text(lines[2] or "", left + 8, y + 39, 15, ui.theme.soft, width - 16)
    end)
end

function Notes.draw(ui, _, hud, time)
    local state = sheet(hud)
    if not state.slot then return overview(ui, hud, state) end
    local x, w = Widgets.column(ui)
    local rows = math.floor((ui.h - 97 - 18 - 92) / 22)
    local bottom = Field.draw(ui, state.text, x, 97, w, rows, "Schreib etwas auf ...", time)
    if state.sure then ui:button("@erase", "Wirklich löschen", x, bottom + 10, w, 38, ui.theme.danger)
    else Widgets.quiet(ui, "@ask", "Notiz löschen", x, bottom + 10, w, 38) end
end

function Notes.press(action, view, hud)
    local state = sheet(hud)
    local slot = tonumber(action:match("^note (%d+)$"))
    if slot then
        state.slot, state.sure, hud.scroll = slot, nil, 0
        state.text = Field.new(Notes.limit, {value = hud.memory:note(slot)})
    elseif action == "ask" then state.sure = true
    elseif action == "erase" and state.slot then
        state.text.value = ""
        hud:show("notes", view)
    end
end

return Notes
