local Layout = {}
Layout.__index = Layout

local function rect(x, y, w, h)
    return {x = x, y = y, w = w, h = h, cx = x + w / 2, cy = y + h / 2}
end

function Layout.contains(r, x, y)
    return x >= r.x and y >= r.y and x < r.x + r.w and y < r.y + r.h
end

function Layout:hit(x, y)
    for _, area in ipairs(self.buttons) do
        if Layout.contains(area, x, y) then return area.action end
    end
    if x < 0 or x >= self.stage or y < 0 or y >= self.h then return "panel" end
end

-- Reserve space for the paging controls even before the catalog has been scanned.
function Layout.metrics()
    local w, h = window.size()
    local side = math.floor(math.max(242, math.min(342, w * 0.28)))
    local small = h < 710 or side < 292
    local pad = small and 12 or 20
    local first, footer = small and 148 or 204, h - (small and 188 or 250)
    local pages = small and 28 or 36
    return setmetatable({
        w = w, h = h, stage = w - side, small = small, pad = pad,
        x = w - side + pad, width = side - pad * 2,
        first = first, footer = footer, pages = pages,
        capacity = math.max(1, math.floor((footer - first - pages) / (small and 43 or 52))),
    }, Layout)
end

function Layout.new(view)
    local l = Layout.metrics()
    local x, w, h, p = l.x, l.width, l.h, l.pad
    local small = l.small
    l.buttons, l.rows = {}, {}
    local function button(action, bx, by, bw, bh)
        local area = rect(bx, by, bw, bh)
        area.action = action
        l.buttons[#l.buttons + 1] = area
        l[action] = area
        return area
    end

    local topH, backW, helpW = small and 36 or 44, small and 58 or 72, small and 80 or 98
    local helpX = l.stage - p - helpW
    button("map", p, p, math.min(l.stage * 0.49, 306), topH)
    button("undo", helpX - 2 * backW - 12, p, backW, topH)
    button("redo", helpX - backW - 6, p, backW, topH)
    button("help", helpX, p, helpW, topH)
    local barH = small and 57 or 72
    l.info = button("panel", p, h - p - barH, l.stage - 2 * p, barH)
    if view.message and view.message ~= "" then
        local noticeH = small and 47 or 57
        l.notice = button("panel", p, l.info.y - noticeH - 8, l.info.w, noticeH)
    end

    local modeY, modeH = small and 67 or 91, small and 35 or 45
    local closeW = small and 48 or 59
    button("quit", x + w - closeW, p, closeW, small and 29 or 35)
    button("place", x, modeY, w / 2, modeH)
    button("select", x + w / 2, modeY, w / 2, modeH)
    local reloadW, reloadH = small and 109 or 134, small and 28 or 35
    button("reload", x + w - reloadW, l.first - reloadH - (small and 8 or 12), reloadW, reloadH)

    local count = #view.items
    local scroll = math.max(1, math.min(view.scroll, count - l.capacity + 1))
    local available = l.footer - l.first - (count > l.capacity and l.pages or 0)
    local rowH = math.min(small and 58 or 77, available / math.max(1, math.min(count, l.capacity)))
    for i = scroll, math.min(count, scroll + l.capacity - 1) do
        local r = button("item:" .. i, x, l.first + (i - scroll) * rowH, w, rowH - (small and 4 or 6))
        r.index = i
        l.rows[#l.rows + 1] = r
    end
    if count > l.capacity then
        local bw = small and 42 or 52
        button("scrollUp", x, l.footer - l.pages, bw, l.pages - 3)
        button("scrollDown", x + w - bw, l.footer - l.pages, bw, l.pages - 3)
    end

    local saveH, toolH = small and 39 or 49, small and 32 or 42
    local go = button("save", x, h - p - saveH, w, saveH)
    local box = button("collisions", x, go.y - toolH - p, w, toolH)
    button("snap", x, box.y - toolH - 4, w, toolH)
    local bw, angle = small and 42 or 53, small and 60 or 75
    local by = l.footer + (small and 16 or 24)
    button("rotateLeft", x + w - bw * 2 - angle, by, bw, toolH)
    button("rotateRight", x + w - bw, by, bw, toolH)
    return l
end

return Layout
