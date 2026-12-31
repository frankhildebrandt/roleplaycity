-- The chat of everybody on duty in the department.
local Field = require("games.linden.devices.field")
local Text = require("games.linden.social.text")
local Widgets = require("games.linden.devices.widgets")
local Parts = require("games.linden.devices.files.parts")
local Chat = {}

function Chat.request() return "open" end
function Chat.place() return "chat" end

local function line(ui, entry, x, bottom, w)
    local lines = Text.wrap(entry.text, ui.fonts.body, 17, w - 8)
    local y = bottom - 24 - #lines * 22
    ui:text(entry.name .. "  ·  " .. Widgets.age(entry.at), x + 2, y + 10, 14, ui.theme.accent, w, nil, "bold")
    for i, text in ipairs(lines) do ui:text(text, x + 2, y + 30 + (i - 1) * 22, 17, ui.theme.ink, w) end
    return y - 10
end

function Chat.draw(ui, a, c)
    local page, talk = c.page, c.data
    if not page.text then page.text = Field.new(Text.limit) page.focus = page.text end
    c.files.unread = nil
    Parts.field(ui, c, "text", page.text, a.x, a.y + a.h - 42, a.w - 110, 1, "Nachricht an die Schicht")
    ui:button("@send", "Senden", a.x + a.w - 100, a.y + a.h - 42, 100, 40)
    local area = {x = a.x, y = a.y, w = a.w, h = a.h - 54}
    if not talk then return Parts.loading(ui, area) end
    if #talk == 0 then return Parts.empty(ui, area, "Noch ist es still", "Schreib deiner Schicht etwas.") end
    c.hud.scroll = math.max(-(#talk - 1), math.min(0, c.hud.scroll))
    ui:clip(area.x, area.y, area.w, area.h)
    local y = area.y + area.h
    for i = #talk + c.hud.scroll, 1, -1 do
        if y < area.y then break end
        y = line(ui, talk[i], area.x, y, area.w)
    end
    overlay.unclip()
end

function Chat.submit(c)
    local text = c.page.text
    if not text or not Text.valid(text.value) then return end
    c:send("chat " .. Text.trim(text.value))
    text.value, c.hud.scroll = "", 0
end

function Chat.press(verb, _, c)
    if verb == "text" then c.page.focus = c.page.text elseif verb == "send" then Chat.submit(c) end
end

return Chat
