local Actions = require("games.linden.economy.actions")
local Carried = require("games.linden.economy.carried")
local Gamepad = require("games.linden.gamepad")
local Goods = require("games.linden.economy.goods")
local Slots = require("games.linden.economy.slots")
local label = require("games.linden.ui.panel").label
local icon = require("games.linden.economy.ui.icons")
local Hotbar = {}
local mint, soft, amber = 0x98e7c9, 0xacc5c8, 0xffc288
local notes = {
    empty = "Freie Taste · Mit I und B belegen", missing = "Nicht in den Taschen",
    active = "Wirkung aktiv · Im Inventar prüfen", busy = "Gerade nicht möglich",
    hands = "Hände voll · Erst etwas ablegen",
    satisfied = "Kein Bedarf · Artikel behalten", error = "Speichern fehlgeschlagen",
    changed = "Bestand aktualisiert · Erneut wählen", used = "Benutzt",
    started = "Noch einmal drücken bricht ab", stopped = "Abgebrochen · Artikel behalten", eating = "Erst eins aufbrauchen",
    drawn = "In der Hand · Rechte Maustaste heben, linke angreifen", holstered = "Weggesteckt",
    unhurt = "Keine Verletzung · Artikel behalten", tending = "Behandlung wirkt noch · Artikel behalten",
    tended = "Versorgt · Heilt jetzt schneller", bleeding = "Blutet noch · Erst verbinden",
    eased = "Die Schmerzen lassen nach", cleared = "Heilt jetzt auch ohne Klinik aus",
    needless = "Hilft hier nicht · Artikel behalten", redeem = "In einer Apotheke einlösen",
    tie = "An Person mit erhobenen Händen",
    clinic = "Das muss die Klinik versorgen", inert = "Lässt sich nicht benutzen",
    unarmed = "Keine Waffe auf der Schnellleiste",
    bandaging = "Bleib stehen", others = "An einer bewusstlosen Person mit F",
}
local raise = "In der Hand · LT heben, RT angreifen"
local settled = {
    started = true, stopped = true, used = true, tended = true, eased = true, cleared = true, drawn = true, holstered = true,
    bandaging = true,
}

function Hotbar.row(state, x, y, width, height, gap)
    local step = (width + gap) / Slots.keys
    local cells = {}
    for i = 1, Slots.keys do
        local id = state and state.quick[i]
        local left = x + (i-1)*step
        cells[i] = {
            kind = "quick", slot = i, id = id, count = id and Carried.count(state, id),
            x = left, y = y, w = step-gap, h = height, cx = left+(step-gap)/2, cy = y+height/2,
        }
    end
    return cells
end

-- Whether this is the thing the cursor is carrying away.
function Hotbar.source(ui, r)
    local source = ui.drag and ui.drag.moved and ui.drag.source
    return source and source.kind == r.kind and source.slot == r.slot and source.key == r.key
end

function Hotbar.draw(fonts, r, selected)
    local w, h = r.w, r.h
    local size = math.min(w, h)
    local px = math.min(16, math.max(12, size*.24))
    overlay.rect(r.x, r.y, w, h, 8, selected and mint or r.id and 0x476a70 or 0x314e56)
    local edge = selected and 2 or 1
    overlay.rect(r.x+edge, r.y+edge, w-edge*2, h-edge*2, 7,
        selected and 0x29544f or r.id and 0x203c43 or 0x122931)
    if r.id then
        icon(r.id, r.cx, r.cy, size*(size < 48 and .65 or .75))
        if r.count == 0 then overlay.rect(r.x+2, r.y+2, w-4, h-4, 6, 0xa610222a) end
        label(fonts.bold, tostring(r.slot), r.x+4, r.y+px*.7, px, mint, px)
        if r.count ~= 1 then
            local qty = r.count == 0 and "0" or "×" .. r.count
            local width = math.min(w*.55, px*(r.count == 0 and 1.15 or 1.9))
            local x, y = r.x+w-2-width/2, r.y+h-px*.66
            overlay.rect(x-width/2, y-px*.53, width, px*1.06, 4, 0xee10232b)
            label(fonts.bold, qty, x, y, px, r.count == 0 and amber or 0xfff9ee, width-3, "center")
        end
    else
        label(fonts.bold, tostring(r.slot), r.cx, r.cy, px+2, selected and mint or soft, w-4, "center")
    end
end

-- Keep the game view clear outside a key press. No refresh timer requests the inventory.
function Hotbar.present(view, fonts, edge)
    local inbox = view.inbox
    local use = inbox and inbox.shortcut
    if not use or not view.me or not view.me.state or Actions.handsBusy(view.me, true) or inbox.call then return end
    local age = clock.now() - use.at
    if age > (use.pending and 4 or 2.4) then
        inbox.shortcut = nil
        return
    end
    local state = use.state or inbox.economy and inbox.economy.state
    local w = window.size()
    edge = edge or w
    local width = math.min(488, edge - 42)
    local x = math.min((w-width)/2, edge-width-20)
    overlay.rect(x-10, 12, width+20, 92, 14, 0xf20c2029)
    local cells = Hotbar.row(state, x, 22, width, 46, 5)
    for i, cell in ipairs(cells) do Hotbar.draw(fonts, cell, i == use.index) end
    local cell = cells[use.index]
    local good = cell and Goods[cell.id]
    local note = use.status == "drawn" and Gamepad.used() and raise or notes[use.status] or (age > 3 and "Keine Antwort · Bestand prüfen" or "Warte auf den Server ...")
    if good then note = good.name .. "   ·   " .. note end
    label(fonts.bold, note, x+width/2, 85, 16, settled[use.status] and mint or amber, width, "center")
    return true
end

return Hotbar
