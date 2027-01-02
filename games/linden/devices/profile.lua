-- The own phone profile: under which name other phones get to know this one.
local People = require("games.linden.devices.people")
local Field = require("games.linden.devices.field")
local Text = require("games.linden.social.text")
local Widgets = require("games.linden.devices.widgets")
local Profile = {title = "Mein Profil", limit = 32}

local function sheet(hud)
    return hud:sheet("profile")
end

-- A name as the server has it, and how it looks without one.
function Profile.shown(name)
    return name ~= "" and name or nil, name ~= "" and name or "Ohne Namen"
end

function Profile.open(_, hud, from)
    local state = sheet(hud)
    if from.app ~= "profile" then state.from = from.app end
    state.name = nil
end

function Profile.back(hud) return sheet(hud).from or "contacts" end
function Profile.field(hud) return sheet(hud).name end

function Profile.draw(ui, view, hud, time)
    local state, number = sheet(hud), view.inbox.number or "-"
    local x, w = Widgets.column(ui, 420)
    local name, label = Profile.shown(view.inbox.profile or view.name)
    People.face(ui, {name = name or number, number = view.inbox.number}, ui.w / 2, 141, 38)
    ui:text(label, ui.w / 2, 198, 25, name and ui.theme.ink or ui.theme.soft, w, "center", "bold")
    ui:text(number, ui.w / 2, 224, 16, ui.theme.soft, w, "center")
    local note = "Diesen Namen und deine Nummer gibst du mit AirShare weiter. Lässt du ihn leer, sehen andere nur die Nummer. Wer dich schon gespeichert hat, behält seinen Eintrag."
    for i, line in ipairs(Text.wrap(note, ui.fonts.body, 16, w - 16)) do
        ui:text(line, x + 8, 262 + (i - 1) * 21, 16, ui.theme.soft, w - 8)
    end
    if not state.name then return ui:button("@name", "Namen ändern", x, 380, w, 42) end
    local y = Field.draw(ui, state.name, x, 380, w, 1, "Ohne Namen", time) + 10
    Widgets.quiet(ui, "@cancel", "Abbrechen", x, y, (w - 10) / 2, 42)
    ui:button("@save", "Speichern", x + (w + 10) / 2, y, (w - 10) / 2, 42)
end

function Profile.press(action, view, hud)
    local state = sheet(hud)
    if action == "name" then
        state.name = Field.new(Profile.limit, {value = Profile.shown(view.inbox.profile or view.name) or ""})
    elseif action == "cancel" then state.name = nil
    elseif action == "save" and state.name then
        hud:send("profile " .. (Text.trim(state.name.value) or ""))
        state.name = nil
    end
end

function Profile.submit(view, hud)
    Profile.press("save", view, hud)
end

return Profile
