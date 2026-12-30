local Inventory = require("games.linden.economy.ui")
local Slots = require("games.linden.editor.slots")
local UI = require("games.linden.ui.panel")
local Duty = {}

-- On duty the wardrobe is a plain list of the civilian outfit that waits in the locker.
function Duty.layout(editor)
    local worn = {}
    for _, slot in ipairs(Slots) do
        local title = Slots.summary(Slots.worn(editor.draft, slot))
        if title then worn[#worn + 1] = {name = slot.name, title = title} end
    end
    local l = UI.layout(1, math.max(6, #worn))
    l.duty, l.worn, l.tabs = true, worn, {}
    l.close = UI.rect(l.x, l.next.y, l.size, l.next.h)
    if editor.economy then
        l.pockets = UI.rect(l.pad, l.titleY - (l.small and 15 or 20), math.min(192, l.stage - 2*l.pad), l.small and 31 or 41)
    end
    return l
end

function Duty.control(editor)
    local pressed, l, x, y = input.pressed, Duty.layout(editor), input.position()
    local function click(r) return r and input.clicked(0) and UI.hit(r, x, y) end
    if editor.economy and (pressed(string.byte("B")) or click(l.pockets)) then
        editor.inventory = Inventory.new(editor)
        return
    end
    if pressed(key.escape) or pressed(key.enter) or pressed(string.byte("I")) or click(l.close) then
        return editor:cancel()
    end
    if x < l.stage and input.mouse(0) then
        editor.preview.player.yaw = editor.preview.player.yaw + input.delta() * 0.011
    end
end

function Duty.draw(editor, l)
    local fonts, size, duty = editor.fonts, l.small and 14 or 17, editor.sheet.duty
    local kcpd = editor.preview.player.kcpd
    local rank = kcpd and "KCPD · " .. require("games.linden.duty.kcpd").ranks[duty]
        or require("games.linden.duty.ranks")[duty]
    UI.draw(l, fonts, editor.profile.name, rank)
    if l.pockets then UI.button(fonts.bold, l.pockets, "B   Taschen & Geld", true, l.small) end
    for i, area in ipairs(l.rows) do
        local piece = l.worn[i]
        if piece then
            UI.row(area)
            UI.label(fonts.bold, piece.name, area.x + 14, area.cy, size, 0xfff9ee, area.w * 0.4 - 14)
            UI.label(fonts.body, piece.title, area.x + area.w - 14, area.cy, size, 0x91e2c6, area.w * 0.6 - 24, "right")
        end
    end
    local hint = kcpd and "Umkleide   ·   K   Zivil   ·   Umschalt+K   Weste" or "Zivilkleidung   ·   Wechsel mit K in der Umkleide"
    UI.label(fonts.bold, hint, l.x, l.note, size - 1, 0xb8c9cd, l.size)
    UI.button(fonts.bold, l.close, "Schließen", true, l.small)
end

return Duty
