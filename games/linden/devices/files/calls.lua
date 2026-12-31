-- The emergency calls of the department. They come from the phones and work like in the emergency app.
local Rescue = require("games.linden.devices.rescue")
local Widgets = require("games.linden.devices.widgets")
local Parts = require("games.linden.devices.files.parts")
local Calls = {}

function Calls.draw(ui, a, c)
    local list = c.view.inbox.cases
    if #list == 0 then return Parts.empty(ui, a, "Alles ruhig", "Neue Notrufe erscheinen hier.") end
    Widgets.list(ui, c.hud, list, a.y, a.y + a.h, 134, Rescue.entry(ui), a.x, a.w)
end

function Calls.press(_, _, c, action)
    Rescue.press(action, c.view, c.hud)
end

return Calls
