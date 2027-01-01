local Panel = require("games.linden.ui.panel")
local Layout = {}
Layout.__index = Layout

function Layout.box(x, y, w, h)
    return {x = x, y = y, w = w, h = h, cx = x+w/2, cy = y+h/2}
end

-- The toolbar and all hit targets share logical window coordinates on both renderers.
function Layout.new(tabs, market, wide)
    local w, h = window.size()
    local small = w < 890 or h < 620
    local pad, gap, bar = small and 12 or 32, small and 6 or 12, small and 33 or 46
    local width, height = math.min(1220, w-2*pad), math.min(848, h-2*pad)
    local x, y = (w-width)/2, (h-height)/2
    local l = setmetatable({
        w = w, h = h, x = x, y = y, width = width, height = height, market = market,
        small = small, pad = pad, gap = gap, bar = bar, tabs = {}, cells = {}, rows = {},
    }, Layout)
    local button = math.min(width*.217, small and 140 or 174)
    l.switch = Layout.box(x, y, button, bar)
    l.close = Layout.box(x+width-button*.82, y, button*.82, bar)
    local step = math.min(150, (width - button*1.82 - 4*gap)/tabs)
    local start = (w-tabs*step)/2 + button*.09
    for i = 1, tabs do l.tabs[i] = Layout.box(start + (i-1)*step, y, step, bar) end
    l.titleY = y + bar + (small and 24 or 44)
    l.note = y + height - (small and 9 or 14)
    local top = l.titleY + (small and 21 or 39)
    local bottom = l.note - (small and 19 or 31)
    local side = market and width*.456 or wide and small and 0 or width*(small and .32 or .30)
    local main = width - side - (side > 0 and 2*gap or 0)
    l.main = Layout.box(x, top, main, bottom-top)
    l.side = Layout.box(x + width-side, top, side, bottom-top)
    l.back = Layout.box(x, bottom-bar, main*.42, bar)
    l.next = Layout.box(x+main*.42+gap, bottom-bar, main*.58-gap, bar)
    return l
end

function Layout:list(page, count)
    local m, visible = self.main, math.min(6, count)
    local step = math.min(self.small and 60 or 85, (m.h-self.bar-self.gap)/visible)
    for i = 1, visible do
        self.rows[i] = Layout.box(m.x, m.y + (i-1)*step, m.w, step-self.gap)
    end
    page.row = math.min(count, page.row)
    page.first = math.max(1, math.min(page.first or 1, page.row, count-visible+1), page.row-visible+1)
end

function Layout:add(r)
    self.cells[#self.cells+1] = r
    r.index = #self.cells
    return r
end

function Layout:hit(x, y)
    for _, cell in ipairs(self.cells) do
        if Panel.hit(cell, x, y) then return cell end
    end
end

-- The next control in one direction. Anything aside from the way counts against it.
function Layout:beside(row, sign)
    local current, best, found = self.cells[row], math.huge, row
    for i, cell in ipairs(self.cells) do
        local dx = (cell.cx - current.cx)*sign
        local score = dx + 4*math.abs(cell.cy - current.cy)
        if dx > 1 and score < best then best, found = score, i end
    end
    return found
end

-- Horizontal movement walks every control, next to a grid it stays in the line. Vertical movement keeps the closest
-- column.
function Layout:focus(page)
    local cells, wheel, pressed = self.cells, input.wheel(), input.pressed
    page.row = math.min(page.row, #cells)
    local previous = page.row
    if self.group and (pressed(key.right) or pressed(key.left)) then
        page.row = self:beside(page.row, pressed(key.right) and 1 or -1)
    elseif pressed(key.right) or wheel < 0 then page.row = page.row % #cells + 1
    elseif pressed(key.left) or wheel > 0 then page.row = (page.row-2) % #cells + 1
    elseif pressed(key.down) or pressed(key.up) then
        local current = cells[page.row]
        local sign = pressed(key.down) and 1 or -1
        local best = math.huge
        for i, cell in ipairs(cells) do
            local dy = (cell.cy - current.cy)*sign
            if dy > 1 then
                local score = dy * 2 + math.abs(cell.cx - current.cx)
                if score < best then best, page.row = score, i end
            end
        end
    end
    local x, y = input.position()
    if page.row ~= previous then page.keyX, page.keyY = x, y
    elseif x ~= page.keyX or y ~= page.keyY or input.clicked(0) or input.clicked(1) then
        page.keyX, page.keyY = nil, nil
    end
    return cells[page.row]
end

return Layout
