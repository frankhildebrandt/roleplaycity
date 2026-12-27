local Layout = require("games.linden.editor.layout")
local Panel = {}
local rect, circle, line = overlay.rect, overlay.circle, overlay.line
local paper, soft, ink, mint, gold = 0xfff9ee, 0xb2c5c6, 0x11232a, 0x8ce3c2, 0xffcf8f
local track, border = 0x243b42, 0x365057

local function centered(font, text, x, y, size, color, spacing)
    local width = font:width(text, size, spacing or 0)
    font:draw(text, math.floor(x - width / 2), math.floor(y - size / 2), size, color, spacing or 0)
end

local function right(font, text, edge, y, size, color)
    font:draw(text, edge - font:width(text, size, 0), y, size, color, 0)
end

local function button(r, color, radius)
    rect(r.x, r.y, r.w, r.h, radius or 10, color)
end

local function chevron(x, y, direction, color)
    line(x + direction * 3, y, x - direction * 3, y - 6, 2.2, color)
    line(x + direction * 3, y, x - direction * 3, y + 6, 2.2, color)
end

local function dice(x, y)
    rect(x - 9, y - 9, 18, 18, 4, mint)
    for i = -1, 1 do circle(x + i * 4, y - i * 4, 1.5, ink) end
end

local function stage(editor, layout)
    local fonts, zoom = editor.fonts, layout.zoom
    local small = layout.compact
    local pad = small and 16 or 34
    circle(pad + 4, pad + 7, 4, gold)
    fonts.bold:draw("LINDENKAI", pad + 17, pad, small and 13 or 15, gold, 2.2)
    local name, size = editor.name, small and 22 or 34
    local available = layout.stage * 0.40 - pad
    size = math.max(16, math.min(size, size * available / fonts.serif:width(name, size, 0)))
    if fonts.serif:width(name, size, 0) > available then
        repeat name = name:sub(1, -2) until #name == 0 or fonts.serif:width(name .. "...", size, 0) <= available
        name = name .. "..."
    end
    fonts.serif:draw(name, pad, pad + 21, size, paper, 0)
    button(zoom, 0xed11232a, zoom.h / 2)
    for i, label in ipairs({"Porträt", "Ganzkörper"}) do
        local selected = (editor.preview.zoom >= 0.5) == (i == 1)
        local x = zoom.x + (i - 1) * zoom.w / 2
        if selected then rect(x + 4, zoom.y + 4, zoom.w / 2 - 8, zoom.h - 8, zoom.h / 2, 0x385158) end
        centered(fonts.bold, label, x + zoom.w / 4, zoom.cy, small and 14 or 17, selected and paper or soft)
    end
    if not small and layout.stage > 490 then
        centered(fonts.body, "Mit der Maus drehen   ·   Mausrad zum Zoomen", zoom.cx,
                 layout.h - 16, 15, 0xe9f3f0)
    end
end

local function header(editor, layout, over)
    local fonts, small = editor.fonts, layout.compact
    local diceButton = layout.random
    local title = small and 27 or 40
    fonts.serif:draw("Charakter", layout.x, diceButton.cy - title * 0.5, title, paper, 0)
    button(diceButton, over(diceButton) and border or track)
    dice(diceButton.x + (small and 16 or 21), diceButton.cy)
    centered(fonts.bold, "Zufall", diceButton.cx + 12, diceButton.cy, small and 14 or 17, paper)
    for i, tab in ipairs(layout.tabs) do
        local selected = i == editor.page
        if over(tab) then button(tab, track, 6) end
        centered(fonts.bold, Layout.tabs[i], tab.cx, tab.cy - 2, small and 16 or 19, selected and mint or soft)
        rect(tab.x, tab.y + tab.h - 3, tab.w, selected and 3 or 1, 0, selected and mint or border)
    end
end

local function controls(row, value, font, size, active)
    if row.kind == "segments" then
        button(row, track)
        local w = row.w / #row.options
        for i, label in ipairs(row.options) do
            local x = row.x + (i - 1) * w
            if i == value then rect(x + 3, row.y + 3, w - 6, row.h - 6, 7, 0x3e6162) end
            centered(font, label, x + w / 2, row.cy, size, i == value and mint or soft)
        end
    elseif row.kind == "swatches" then
        for i, color in ipairs(row.options) do
            local x = row.x + row.radius + 3 + (i - 1) * row.gap
            if i == value then circle(x, row.cy, row.radius + 3, mint) end
            circle(x, row.cy, row.radius + 1, i == value and ink or border)
            circle(x, row.cy, row.radius - 1, color)
        end
    elseif row.kind == "stepper" then
        button(row, track)
        chevron(row.x + 21, row.cy, -1, mint)
        chevron(row.x + row.w - 21, row.cy, 1, mint)
        centered(font, row.options[value], row.cx, row.cy, size, paper)
    else
        local y = row.cy - row.h * 0.17
        local x = row.x + (value - 1) * row.w / 8
        rect(row.x, y - 2, row.w, 4, 2, border)
        rect(row.x, y - 2, x - row.x, 4, 2, mint)
        for i = 0, 8 do circle(row.x + i * row.w / 8, y, 2.7, i < value and mint or 0x738a8d) end
        circle(x, y, active and 8 or 7, mint)
        circle(x, y, 3, ink)
        font:draw(row.options[1], row.x, y + 8, size - 2, soft, 0)
        right(font, row.options[2], row.x + row.w, y + 8, size - 2, soft)
    end
end

function Panel.draw(editor, layout)
    local mx, my = input.position()
    local function over(r) return Layout.contains(r, mx, my) end
    local fonts, size = editor.fonts, layout.compact and 15 or 19
    stage(editor, layout)
    rect(layout.stage, 0, layout.w - layout.stage, layout.h, 0, ink)
    rect(layout.stage, 0, 1, layout.h, 0, border)
    header(editor, layout, over)
    for i, row in ipairs(layout.rows) do
        local value = editor.draft[row.id]
        local active = over(row) or (editor.keyboard and editor.row == i)
        fonts.bold:draw(row.label, row.x, row.top, size, active and mint or paper, 0)
        local detail = row.names and row.names[value]
        if row.kind == "slider" then detail = value == 5 and "Neutral" or ("%+d"):format(value - 5) end
        if row.kind == "stepper" then detail = value .. " / " .. #row.options end
        if detail then right(fonts.body, detail, row.x + row.w, row.top, size - 1, soft) end
        controls(row, value, fonts.bold, size, active)
    end
    local cancel, save = layout.cancel, layout.save
    rect(layout.x, layout.footer, layout.size, 1, 0, border)
    button(cancel, over(cancel) and border or track)
    button(save, over(save) and 0xb5f4dd or mint)
    centered(fonts.bold, "Abbrechen", cancel.cx, cancel.cy, size, paper)
    centered(fonts.bold, "Speichern", save.cx, save.cy, size, ink)
end

return Panel
