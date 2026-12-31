-- The messages of the hotline. They come from the phones and work like in the emergency app.
local Rescue = require("games.linden.devices.rescue")
local Widgets = require("games.linden.devices.widgets")
local Parts = require("games.linden.devices.files.parts")
local Calls = {}

function Calls.draw(ui, a, c)
    if not c:may("hotline") then return Parts.empty(ui, a, "Kein Zugriff", "Dein Rang sitzt nicht an der Hotline.") end
    if not c.view.inbox.hotline then return Rescue.signing(ui, a.x, a.y, a.w) end
    Widgets.quiet(ui, "@desk 0", "Von der Hotline abmelden", a.x + a.w - 230, a.y, 230, 32)
    Parts.title(ui, "Du bist an der Hotline angemeldet", a.x, a.y + 16, a.w - 240)
    local list, top = c.view.inbox.cases, a.y + 42
    if #list == 0 then return Parts.empty(ui, a, "Alles ruhig", "Neue Nachrichten erscheinen hier.") end
    Widgets.list(ui, c.hud, list, top, a.y + a.h, 134, Rescue.entry(ui), a.x, a.w)
end

function Calls.press(_, _, c, action)
    Rescue.press(action, c.view, c.hud)
end

return Calls
