-- A list of rows that scrolls with the wheel and the arrow keys. A row has a title, a detail and a value, or it is the
-- head of a group.
local Panel = require("games.linden.ui.panel")
local Style = require("games.linden.treasury.ui.style")
local List = {}

local function heights(small)
    return small and 34 or 46, small and 4 or 6
end

-- How many rows fit into an area.
function List.room(area, small)
    local height, gap = heights(small)
    return math.max(1, math.floor((area.h + gap) / (height + gap)))
end

local function place(area, small, i)
    local height, gap = heights(small)
    return Panel.rect(area.x, area.y + (i - 1) * (height + gap), area.w, height)
end

local function bound(page, count, room)
    page.scroll = math.max(0, math.min(page.scroll, count - room))
end

-- Move the choice over the heads and keep it in sight.
local function step(page, rows, room, delta)
    local index = page.index or delta > 0 and 0 or 1
    repeat index = index + delta until not rows[index] or not rows[index].head
    if not rows[index] then return end
    page.index = index
    page.scroll = math.max(math.min(page.scroll, rows[index - 1] and rows[index - 1].head and index - 2 or index - 1), index - room)
end

-- A thin mark beside the area shows which part of a longer list is in sight.
function List.bar(area, count, room, scroll)
    if count <= room then return end
    local height = math.max(20, area.h * room / count)
    overlay.rect(area.x + area.w + 5, area.y + (area.h - height) * scroll / (count - room), 3, height, 1, Style.line)
end

-- Returns the row that somebody clicked.
function List.control(page, rows, area, small)
    local room, wheel = List.room(area, small), input.wheel()
    if input.pressed(key.up) then step(page, rows, room, -1) end
    if input.pressed(key.down) then step(page, rows, room, 1) end
    if wheel ~= 0 then page.scroll = page.scroll + (wheel > 0 and -2 or 2) end
    bound(page, #rows, room)
    if not input.clicked(0) then return end
    for i = 1, room do
        local index = page.scroll + i
        if rows[index] and not rows[index].head and Panel.hit(place(area, small, i), input.position()) then
            page.index = index
            return rows[index]
        end
    end
end

function List.draw(fonts, page, rows, area, small)
    local room, size = List.room(area, small), small and 14 or 17
    bound(page, #rows, room)
    for i = 1, math.min(room, #rows - page.scroll) do
        local index, r = page.scroll + i, place(area, small, i)
        local row, pad = rows[index], small and 10 or 16
        if row.head then
            Panel.label(fonts.bold, row.title, r.x, r.y + r.h - size, size, Style.mint, r.w)
        else
            Panel.row(r, page.index == index)
            local dy = (row.detail or row.note) and (small and 7 or 10) or 0
            Panel.label(fonts.bold, row.title, r.x + pad, row.detail and r.cy - dy or r.cy, size, Style.paper, r.w * 0.6)
            if row.detail then Panel.label(fonts.body, row.detail, r.x + pad, r.cy + dy, size - 3, Style.soft, r.w * 0.6) end
            local y = row.note and r.cy - dy or r.cy
            Panel.label(fonts.bold, row.value or "", r.x + r.w - pad, y, size, row.tone or Style.paper, r.w * 0.34, "right")
            if row.note then Panel.label(fonts.body, row.note, r.x + r.w - pad, r.cy + dy, size - 3, Style.soft, r.w * 0.34, "right") end
        end
    end
    List.bar(area, #rows, room, page.scroll)
end

return List
