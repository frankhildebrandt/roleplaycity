-- Where the rows and buttons of a page are. A form shows all its rows, a list turns pages below its pinned rows.
local Pages = require("games.linden.gamemaster.pages")
local Panel = require("games.linden.ui.panel")
local rect = Panel.rect
local Layout = {}

-- The part of a row that holds its text or its choice.
local function zone(cell, small)
    local x = cell.x + cell.w * (small and 0.29 or 0.36)
    return rect(x, cell.y, cell.x + cell.w - x, cell.h)
end

local function form(l, page)
    local at = 1
    for i, row in ipairs(page.rows) do
        local first, last = l.rows[at], l.rows[at + (row.tall and (l.small and 2 or 1) or 0)]
        local cell = rect(first.x, first.y, first.w, last.y + last.h - first.y)
        cell.at, cell.zone = i, zone(cell, l.small)
        l.cells[i], at = cell, at + (row.tall and (l.small and 3 or 2) or 1)
    end
end

local function list(l, page, at)
    local pinned, room = page.pinned or 0, #l.rows - (page.pinned or 0)
    local rest = #page.rows - pinned
    if rest > room then room = room - 1 end
    l.pages = math.max(1, math.ceil(rest / room))
    l.page = math.max(1, math.ceil((at - pinned) / room))
    local before = (l.page - 1) * room
    for i = 1, #page.rows do
        local slot = i <= pinned and i or i - before
        if i <= pinned or slot > pinned and slot <= pinned + room then
            local cell = l.rows[slot]
            cell.at, cell.zone = i, zone(cell, l.small)
            l.cells[#l.cells + 1] = cell
        end
    end
    function l.turn(delta) return pinned + (l.page - 1 + delta) % l.pages * room + 1 end
    if l.pages == 1 then return end
    local row = l.rows[#l.rows]
    local w, h = row.w * 0.32, math.min(37, row.h)
    l.previous, l.more = rect(row.x, row.cy - h / 2, w, h), rect(row.x + row.w - w, row.cy - h / 2, w, h)
    l.pager = row
end

-- Close stays on the left, the main button on the right.
local function buttons(l, page)
    local shares = page.extra and page.main and {0.26, 0.41, 0.33} or (page.extra or page.main) and {0.44, 0.56} or {1}
    local gap, x = l.small and 6 or 9, l.x
    local areas = {}
    for i, share in ipairs(shares) do
        local w = (l.size - gap * (#shares - 1)) * share
        areas[i], x = rect(x, l.back.y, w, l.back.h), x + w + gap
    end
    l.back, l.extra = areas[1], page.extra and areas[2]
    l.main = page.main and areas[#areas]
end

function Layout.of(page, at)
    local l = Panel.layout(#Pages.tabs, 6)
    if not page.form then
        local space = l.note - (l.small and 15 or 22) - l.rows[1].y
        l = Panel.layout(#Pages.tabs, math.max(4, math.floor(space / (l.small and 42 or 62))))
    end
    l.cells = {}
    if page.form then form(l, page) else list(l, page, at) end
    buttons(l, page)
    return l
end

return Layout
