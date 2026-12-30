local Closure = require("games.linden.editor.coat_closure")
local Icons = require("games.linden.editor.gear_icons")
local Slots = require("games.linden.editor.slots")
local UI = require("games.linden.ui.panel")
local Gear = {}

-- Share the footer with the zoom control, stacking the two buttons on narrow screens.
local function closure(editor, l)
    local view = editor.preview.view
    if editor.preview.zoom >= 0.5 and view and view ~= "jacket" and view ~= "full" and view ~= "torso" and view ~= "shirt" then return end
    local label = Closure.label(editor.draft)
    if not label then return end
    local zoom = l.zoom
    local w, h = math.min(l.stage - 24, l.compact and 154 or 195), zoom.h
    local x, y = (l.stage - w) / 2, zoom.y
    local left = (l.stage - w - zoom.w - 8) / 2
    if left >= 12 then
        x, zoom.x = left, left + w + 8
        zoom.cx = zoom.x + zoom.w / 2
    else
        w = math.min(w, l.stage * 0.58)
        x, y = (l.stage - w) / 2, y - h - 5
    end
    l.previewBottom = y
    l.closure = UI.rect(x, y, w, h)
    l.closure.label = label
end

-- Two columns follow the body from head to toe. Names appear as soon as the stage has room.
function Gear.layout(editor, l)
    closure(editor, l)
    local small = l.compact
    local pad, top = small and 8 or 24, small and 55 or 90
    local span = l.zoom.y - top - (small and 10 or 20)
    local rows = #Slots / 2
    local step = math.min(88, span / rows)
    local size = math.floor(math.min(62, step - (step < 40 and 4 or 7), l.stage * 0.145))
    local w = l.stage >= 685 and size >= 36 and math.min(218, l.stage * 0.238) or size
    local y = top + (span - rows * step) / 2
    l.gear = {}
    for i, slot in ipairs(Slots) do
        local worn = Slots.worn(editor.draft, slot)
        local cy = y + ((i - 1) % rows + 0.5) * step
        local r = UI.rect(i <= rows and pad or l.stage - pad - w, cy - size / 2, w, size)
        r.slot, r.worn = slot, worn
        r.title = editor.rack and editor.rack:title(slot) or Slots.summary(worn)
        r.field = worn[1] and worn[1].field
        r.selected = slot == Slots.of(editor.section)
        l.gear[i] = r
    end
    return l
end

local function close(r, x, y)
    local size = math.min(22, r.h * 0.45)
    return x >= r.x + r.w - size and y <= r.y + size
end

-- The first click shows what is worn there. An empty or already open slot leads on to the selection.
function Gear.click(editor, l, x, y, remove)
    if not l.gear then return end
    if not remove and l.closure and UI.hit(l.closure, x, y) then
        Closure.toggle(editor)
        return true
    end
    for _, r in ipairs(l.gear) do
        if UI.hit(r, x, y) then
            if r.title and (remove or close(r, x, y)) then
                editor:strip(r.slot)
            elseif not remove then
                if not r.selected then editor:visit(r.slot) end
                local open = r.slot == Slots.of(editor.section) and (r.selected or not r.title)
                if open and not editor.rack then editor:browse(editor.row) end
            end
            return true
        end
    end
end

local mint, soft, ink = 0x91e2c6, 0x9ab4bb, 0x10232b

local function mark(r, color)
    local pad = math.min(11, r.h * 0.22)
    local cx, cy = r.x + r.w - pad, r.y + pad
    if r.title then
        overlay.line(cx-3, cy-3, cx+3, cy+3, 1.6, color)
        overlay.line(cx-3, cy+3, cx+3, cy-3, 1.6, color)
    else
        overlay.line(cx-3, cy, cx+3, cy, 1.6, color)
        overlay.line(cx, cy-3, cx, cy+3, 1.6, color)
    end
end

function Gear.draw(l, fonts)
    if not l.gear then return end
    if l.closure then
        UI.button(fonts.bold, l.closure, "V   " .. l.closure.label, false, l.compact)
    end
    local mx, my = input.position()
    local tip
    for _, r in ipairs(l.gear) do
        local x, y, w, h = r.x, r.y, r.w, r.h
        local hot = UI.hit(r, mx, my)
        local tint = (r.title or r.selected) and mint or soft
        local edge = hot and 0xffc399 or r.selected and mint or r.title and 0xcd4f8b7f or 0x8759757d
        local line = r.selected and 2.5 or 1.5
        overlay.rect(x, y, w, h, 10, edge)
        overlay.rect(x+line, y+line, w-2*line, h-2*line, 9, r.selected and 0xfe2d5553 or hot and 0xfe304c52 or 0xfa152b33)
        Icons(r.slot.icon, x + math.min(h, w) * 0.48, r.cy, h * 0.58, tint)
        if w > h then
            local size = math.min(16, h * 0.30)
            UI.label(fonts.bold, r.slot.name, x+h, r.cy-h*0.18, size, tint, w-h-18)
            UI.label(fonts.body, r.title or "Frei", x+h, r.cy+h*0.18, size, r.title and 0xfff9ee or soft, w-h-8)
        elseif hot then
            tip = r.slot.name .. " · " .. (r.title or "Frei")
        end
        if w > h or hot or r.title then mark(r, hot and r.title and close(r, mx, my) and 0xffc399 or tint) end
    end
    if tip then
        local width, cy = math.min(l.stage - 16, 280), (l.previewBottom or l.zoom.y) - 16
        overlay.rect((l.stage-width)/2, cy-12, width, 24, 6, ink)
        UI.label(fonts.bold, tip, l.stage/2, cy, 14, mint, width-12, "center")
    end
end

return Gear
