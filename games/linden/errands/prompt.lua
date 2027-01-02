-- The way to the recipients while somebody carries parcels, and the key at the board or in front of a recipient.
local Board = require("games.linden.errands.board")
local Gamepad = require("games.linden.gamepad")
local Handle = require("games.linden.handle")
local Panel = require("games.linden.ui.panel")
local hint = require("games.linden.ui.hint")
local Prompt = {}

local function away(me, goal)
    local metres = math.sqrt((goal.x - me.x)^2 + (goal.z - me.z)^2)
    if metres < 1000 then return ("%d m"):format(math.floor(metres/10 + 0.5) * 10) end
    return (("%.1f km"):format(metres / 1000):gsub("%.", ","))
end

Prompt.away = away

-- A strip at the top edge for each recipient, also at the wheel.
function Prompt.guide(view, fonts)
    local me, inbox = view.me, view.inbox
    local errands = inbox and inbox.errands
    if not errands or not me or not me.state or inbox.paused then return end
    local w = window.size()
    for i, goal in ipairs(errands.goals) do
        local count = errands.carried[goal.id]
        local text = ("%s   ·   %s"):format((count > 1 and count .. " × " or "") .. goal.name, away(me, goal))
        local width = math.min(w - 24, fonts.bold:width(text, 15, 0) + 36)
        local y = 14 + (i - 1) * 36
        overlay.rect((w - width)/2, y, width, 32, 10, 0xe05b1f2a)
        Panel.label(fonts.bold, text, w/2, y + 16, 15, 0xfff3dc, width - 16, "center")
    end
end

-- First aid comes before the board. A parcel somebody laid down there shares the line with it.
local function label(view)
    local pad = Gamepad.used()
    local deed, goal, room = Handle.at(view)
    if deed == "deliver" then
        local count = view.inbox.errands.carried[goal.id]
        return (pad and "B" or "F") .. "   ·   " .. (count > 1 and count .. " Pakete übergeben" or "Paket übergeben")
    end
    if not Board.at(view.me) or deed == "aid" then return end
    local lift = deed == "lift" and room and "   ·   " .. (pad and "B" or "F") .. " Aufheben" or ""
    return (pad and "X" or "E") .. "   ·   " .. Board.name .. lift
end

function Prompt.draw(view, fonts)
    local inbox = view.inbox
    if not view.me or not view.me.state or not inbox or not inbox.errands or inbox.paused or inbox.warning then return false end
    local text = label(view)
    if text then hint(fonts.bold, text, 64) end
    return text ~= nil
end

return Prompt
