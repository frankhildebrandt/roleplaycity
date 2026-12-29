local Atlas = require("games.linden.island.atlas")
local Places = require("games.linden.places")
local Layout = {groups = Atlas.groups}
Layout.__index = Layout

function Layout.bounds(group)
    return Layout.groups[group] == Atlas.klint.stops and Atlas.klint.bounds or Atlas.bounds
end

local function clamp(value, lo, hi) return math.max(lo, math.min(hi, value)) end
local function box(x, y, w, h)
    return {x = x, y = y, w = w, h = h, cx = x + w / 2, cy = y + h / 2}
end

function Layout.contains(area, x, y)
    return x >= area.x and x < area.x + area.w and y >= area.y and y < area.y + area.h
end

function Layout:point(p)
    return self.ox + p.x * self.scale, self.oy + p.z * self.scale
end

-- Keep the compass and zoom controls clear as the city moves underneath.
local function guide(layout, x, y, half)
    if not layout.klint or layout.zoom == 1 or y > 52 then return false end
    return x-half < 128 or x+half > layout.stage - (layout.stage > 520 and 270 or 170)
end

function Layout:label(x, y, width, height)
    local function overlaps(px, py, w, h)
        return math.abs(px - x) < (w + width) / 2 + 3 and math.abs(py - y) < (h + height) / 2 + 3
    end
    if x < width / 2 or x > self.stage - width / 2 or y < height / 2 or y > self.bottom - height / 2 then
        return false
    end
    if guide(self, x, y, width/2) or overlaps(self.px, self.py, 22, 22) then return false end
    for _, pin in ipairs(self.pins) do
        if overlaps(pin.x, pin.y, pin.radius * 2, pin.radius * 2) then return false end
    end
    for _, label in ipairs(self.labels) do
        if overlaps(label.x, label.y, label.w, label.h) then return false end
    end
    self.labels[#self.labels + 1] = {x = x, y = y, w = width, h = height}
    return true
end

local function free(layout, x, y, radius)
    if x < radius or x > layout.stage - radius or y < radius or y > layout.bottom - radius then return false end
    if guide(layout, x, y, radius) then return false end
    if (layout.px - x)^2 + (layout.py - y)^2 < (12 + radius)^2 then return false end
    for _, pin in ipairs(layout.pins) do
        if (pin.x - x)^2 + (pin.y - y)^2 < (pin.radius + radius + 3)^2 then return false end
    end
    return true
end

-- Separate nearby destinations at overview scale without moving their arrival points.
local offsets = {{0, 0}, {1, 0}, {-1, 0}, {0, -1}, {0, 1}, {1, 1}, {-1, -1}, {-1, 1}, {1, -1}}
-- Additional markers in the old town use a second ring at island scale.
for i = -2, 2 do
    for j = -2, 2 do
        if math.max(math.abs(i), math.abs(j)) == 2 then offsets[#offsets + 1] = {i, j} end
    end
end
local function pins(layout, group, active, first, last)
    local radius = active and layout.radius or 4
    local gap = radius * 2 + 6
    for index = first or 1, last or #Layout.groups[group] do
        local item = Layout.groups[group][index]
        local px, py = layout:point(item)
        for _, offset in ipairs(offsets) do
            local x, y = px + offset[1] * gap, py + offset[2] * gap
            if free(layout, x, y, radius) then
                layout.pins[#layout.pins + 1] = {
                    x = x, y = y, px = px, py = py, group = group, index = index, radius = radius,
                }
                break
            end
            if not active then break end
        end
    end
end

function Layout:pin(x, y)
    local nearest, best = nil, math.huge
    for _, pin in ipairs(self.pins) do
        local distance = (x - pin.x)^2 + (y - pin.y)^2
        if distance < best and distance <= (pin.radius + 4)^2 then nearest, best = pin, distance end
    end
    if nearest then return nearest.group, nearest.index end
end

-- Keep the cursor's ground point stationary on zoom and restore the whole island at 1x.
function Layout:move(map, zoom, x, y, dx, dy)
    local bounds = self.bounds
    local width, depth = bounds.right - bounds.left, bounds.bottom - bounds.top
    map.zoom = clamp(zoom, 1, map.pin and 24 or 6)
    local factor = 0.5 / map.zoom
    local shift = (1 - self.zoom / map.zoom) / self.scale
    local cx = map.cx + (x - self.stage / 2) * shift - dx / self.scale
    local cz = map.cz + (y - self.cy) * shift - dy / self.scale
    map.cx = clamp(cx, bounds.left + width * factor, bounds.right - width * factor)
    map.cz = clamp(cz, bounds.top + depth * factor, bounds.bottom - depth * factor)
end

-- Each location page has five numbered destinations. Map and list share that range.
local function places(layout, map, top)
    local height = layout.small and 26 or 36
    local page = Places.page(map.index)
    local first = Places.first(page)
    layout.page = Places.sections[page] .. "  ·  " .. page .. "/" .. #Places.sections
    layout.prev = box(layout.x, top, height + 4, height)
    layout.next = box(layout.x + layout.size - height - 4, top, height + 4, height)
    return top + height + 4, first, Places.size
end

-- Scroll just far enough to keep the selection visible, including after a resize.
local function rows(layout, map, top)
    local first, count
    if layout.targets == Atlas.places then top, first, count = places(layout, map, top) end
    local space, total = layout.footer - top - 5, #layout.targets
    if not first then
        count = clamp(math.floor(space / (layout.small and 24 or 30)), 1, total)
        first = clamp(map.first or 1, map.index - count + 1, map.index)
        first = clamp(first, 1, total - count + 1)
    end
    local height = math.min(layout.small and 33 or 52, space / count)
    for i = 1, count do
        local row = box(layout.x, top + (i - 1) * height, layout.size, height)
        row.index = first + i - 1
        layout.rows[i] = row
    end
    if not layout.page and count < total then
        local step = space / total
        layout.scroll = box(layout.x + layout.size + 4, top + (first - 1) * step, 3, count * step)
    end
end

function Layout.new(map, player)
    local w, h = window.size()
    if map.frame then w, h = map.frame.w, map.height end
    local side = math.floor(clamp(w * 0.34, 246, 432))
    local small, stage = h < 640 or side < 325, w - side
    local pad = small and 12 or 23
    local x, size = stage + pad, side - pad * 2
    local top, tabH = small and 60 or 96, small and 27 or 40
    local rowsY = top + tabH + (small and 4 or 10)
    local footer = h - (small and 96 or 152)
    local targets = Layout.groups[map.group]
    local bounds = Layout.bounds(map.group)
    local width, depth = bounds.right - bounds.left, bounds.bottom - bounds.top
    local buttonH, closeW = small and 32 or 46, small and 39 or 54
    local scale = map.zoom * math.min((stage - 2 * pad) / width, (h - 5 * pad) / depth)
    local cy = h / 2 - pad / 2
    local self = setmetatable({
        bounds = bounds, klint = targets == Atlas.klint.stops,
        w = w, h = h, stage = stage, pad = pad, x = x, size = size, small = small,
        radius = small and 8 or 10, targets = targets, rows = {}, pins = {}, labels = {}, footer = footer,
        bottom = h - (small and 29 or 42),
        close = box(x + size - closeW, pad, closeW, tabH),
        go = box(x, h - pad - buttonH, size, buttonH),
        tabs = {},
        cy = cy, scale = scale, zoom = map.zoom, ox = stage / 2 - map.cx * scale, oy = cy - map.cz * scale,
    }, Layout)
    local tabWidth = size / #Layout.groups
    for i = 1, #Layout.groups do
        self.tabs[i] = box(x + (i - 1) * tabWidth, top, tabWidth, tabH)
    end
    rows(self, map, rowsY)
    self.px, self.py = self:point(player)
    if self.page then
        pins(self, map.group, true, self.rows[1].index, self.rows[#self.rows].index)
    else
        pins(self, map.group, true)
        for group, items in ipairs(Layout.groups) do
            if group ~= map.group and items ~= Atlas.places and Layout.bounds(group) == bounds then
                pins(self, group, false)
            end
        end
    end
    return self
end

return Layout
