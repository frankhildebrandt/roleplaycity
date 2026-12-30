local UI = require("games.linden.ui.panel")
local View = {}
local mint, soft, ink = 0x91e2c6, 0xb8c9cd, 0x11232a
local labels = {"Auto", "Outfit", "Ohne Jacke", "Wäsche"}

-- Reserve one shared header for the fitting room, inventory and garment detail pages.
function View.layout(editor, l)
    if l.gallery then return l end
    local pad = l.compact and 12 or 28
    local h, y = l.undo.h, l.undo.y
    local right, left = l.undo.x - 7, pad
    if editor.sheet and editor.economy and not editor.picker then
        local width = l.stage >= 420 and 183 or l.stage >= 285 and 84 or h
        l.pockets = UI.rect(left, y, width, h)
        left = left + width + 6
    elseif l.stage >= 690 then
        left = math.min(l.stage * 0.30, 250)
        l.identityWidth = left - pad - 14
    end
    local reset = right - left >= 435 and 112 or h
    local room = right - left - reset - 5
    local width = math.min(room, room >= 346 and 410 or 218)
    local x = math.max(left, math.min(right - width - reset - 5, (l.stage - width - reset - 5)/2))
    l.recenter = UI.rect(x + width + 5, y, reset, h)
    l.layers = UI.rect(x, y, width, h)
    if width >= 346 then
        for i, label in ipairs(labels) do
            local w = (width - 6) / #labels
            local r = UI.rect(x + 3 + (i-1)*w, y + 3, w, h-6)
            r.label = label
            l.layers[i] = r
        end
    end
    return l
end

-- Manual layer choices only affect the large mirror. Keep the current trial and history intact.
function View.control(editor, l, x, y)
    local r, preview = l.layers, editor.preview
    if not r then return end
    local click = input.clicked(0)
    if input.pressed(string.byte("C")) or click and UI.hit(l.recenter, x, y) then
        preview:reset()
    elseif input.pressed(string.byte("L")) then
        preview:layer(input.down(key.shift) and -1 or 1)
    elseif click and UI.hit(r, x, y) then
        if #r == 0 then
            preview:layer(x < r.x + r.w * 0.28 and -1 or 1)
        else
            for i, button in ipairs(r) do
                if UI.hit(button, x, y) then preview:layer(i - (preview.level or 1)) end
            end
        end
    else
        return
    end
    editor.drag = nil
    return true
end

local function resetIcon(x, y, color)
    local px, py = x+6, y+1
    for i = 1, 15 do
        local theta = -i * math.pi / 10
        local nx, ny = x + math.cos(theta)*6, y+1 + math.sin(theta)*6
        overlay.line(px, py, nx, ny, 1.8, color)
        px, py = nx, ny
    end
    overlay.line(x, y+7, x-3, y+3, 1.8, color)
    overlay.line(x, y+7, x-4, y+10, 1.8, color)
end

function View.draw(editor, l)
    local r, home, preview = l.layers, l.recenter, editor.preview
    if not r then return end
    local font, size = editor.fonts.bold, r.h < 35 and 13 or 15
    local mx, my = input.position()
    overlay.rect(r.x, r.y, r.w, r.h, 9, 0xf511232a)
    for i, button in ipairs(r) do
        local active = i == (preview.level or 1)
        if active or UI.hit(button, mx, my) then
            overlay.rect(button.x, button.y, button.w, button.h, 7, active and mint or 0x345057)
        end
        UI.label(font, button.label, button.cx, r.cy, size, active and ink or soft, button.w-8, "center")
    end
    if #r == 0 then
        for _, dir in ipairs({-1, 1}) do
            local x = r.cx + dir * (r.w/2 - 12)
            overlay.line(x-dir*2, r.cy-4, x+dir*2, r.cy, 2, mint)
            overlay.line(x-dir*2, r.cy+4, x+dir*2, r.cy, 2, mint)
        end
        UI.label(font, preview:layerName(), r.cx, r.cy, size, preview:layerActive() and mint or soft, r.w-34, "center")
    end
    overlay.rect(home.x, home.y, home.w, home.h, 9, UI.hit(home, mx, my) and 0x385158 or 0xf511232a)
    local full = home.w > home.h
    resetIcon(full and home.x + 18 or home.cx, home.cy - 1, mint)
    if full then UI.label(font, "Ganzfigur", home.x+33, home.cy, size, soft, home.w-40) end
    local tip = UI.hit(home, mx, my) and "C   Ansicht zurücksetzen" or UI.hit(r, mx, my) and "L   Vorschau · " .. preview:layerName()
    if tip then
        local width = math.min(l.stage - 12, font:width(tip, 13, 0) + 22)
        overlay.rect((l.stage-width)/2, r.y+r.h+4, width, 24, 6, ink)
        UI.label(font, tip, l.stage/2, r.y+r.h+16, 13, mint, width-10, "center")
    end
end

return View
