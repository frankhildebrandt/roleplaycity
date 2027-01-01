local Closure = require("games.linden.editor.coat_closure")
local Bags = require("games.linden.economy.bags")
local Goods = require("games.linden.economy.goods")
local Hotbar = require("games.linden.economy.ui.hotbar")
local Layout = require("games.linden.economy.ui.layout")
local Pawn = require("games.linden.economy.pawn")
local Space = require("games.linden.economy.space")
local Grid = {draw = require("games.linden.economy.ui.tiles")}

local function tile(group, slot, id)
    local x, y = (slot-1)%group.columns, math.floor((slot-1)/group.columns)
    local good = Goods[id]
    local w = math.min(good and good.w or 1, group.columns-x)
    local h = math.min(good and good.h or 1, 2-y)
    if group.legacy then w, h = 1, 2 end
    local r = Layout.box(group.x+x*group.dx, group.y+y*group.dy, w*group.dx-group.gap, h*group.dy-group.gap)
    r.kind, r.slot, r.id = group.kind, slot, id
    return r
end

local function container(ui, l, kind, top, height)
    local m, bag = l.main, ui.state[kind]
    local columns, gap = Bags[kind].columns, l.small and 4 or 7
    local dx = math.min((m.w-(l.small and 106 or 177)+gap)/columns, (height+gap)*.6)
    local dy = math.min((height+gap)/2, dx*1.25)
    local x = m.x + m.w - columns*dx + gap
    local group = {kind = kind, columns = columns, gap = gap, dx = dx, dy = dy, x = x,
        y = top + (height+gap)/2-dy, cy = top + height/2, height = height, cells = {}}
    l.grids[kind], l.groups[#l.groups+1] = group, group
    local row, legacy = Bags.row(ui.state, kind)
    local map = legacy and {} or Space.map(columns, row)
    group.legacy = legacy
    if legacy then ui.hint = "Altbestand · Per Rechtsklick einzelne Stücke verbrauchen oder umpacken" end
    l[kind] = {}
    for i = 1, legacy and columns or 2*columns do
        if not map[i] or map[i] == i then
            local r = tile(group, i, row[i])
            if r.id then r.count = (legacy or Goods[r.id].stack) and bag[r.id] or 1 end
            group.cells[#group.cells+1] = l:add(r)
            l[kind][i] = r
        else
            l[kind][i] = l[kind][map[i]]
        end
    end
end

-- Only what the person carries takes up room, plus the locker at the motel.
local function carried(ui)
    local kinds = {"pocket"}
    if ui.state.pack then kinds[#kinds+1] = "pack" end
    if ui.here == "motel" and ui.state.locker then kinds[#kinds+1] = "locker" end
    return kinds
end

function Grid.layout(ui, l)
    ui.title, ui.hint = "Inventar", Pawn.open(ui.here) and "Verkaufen per Rechtsklick oder Eingabe auf den Gegenstand"
        or "Artikel ziehen · Rechtsklick oder Eingabe für Aktionen"
    local m, gap = l.main, l.gap
    l.jacket = Layout.box(l.side.x, l.titleY-l.bar/2, l.side.w, l.bar)
    if ui.editor.sheet and not ui.editor.sheet.duty then
        l.jacket.label = Closure.label(ui.editor.draft)
    end
    l.groups, l.grids = {}, {}
    local kinds = carried(ui)
    local h = math.min(l.small and 60 or 86, (m.w-7*gap)/8, m.h*.16)
    local y = m.y + m.h - h
    l.quickY = y - (l.small and 13 or 22)
    local step = (l.quickY - m.y - (l.small and 12 or 19)) / #kinds
    for i, kind in ipairs(kinds) do container(ui, l, kind, m.y + (i-1)*step, step-gap) end
    l.quick = Hotbar.row(ui.state, m.x, y, m.w, h, gap)
    for _, cell in ipairs(l.quick) do l:add(cell) end
end

-- Keep the grabbed end under the cursor. Over another item, snap to its anchor for a swap.
function Grid.target(ui, l, r, dst, mx, my)
    local group = l.grids[dst.kind]
    if group.legacy or l.grids[r.kind].legacy then return nil, "Einzeln umpacken" end
    local slot = dst.slot
    if not dst.id or r.index == dst.index then
        local src, drag = l.grids[r.kind], ui.drag
        slot = slot + math.floor((mx-dst.x)/group.dx) + math.floor((my-dst.y)/group.dy)*group.columns
        local x = math.floor((drag.x-r.x)/src.dx)
        local y = math.floor((drag.y-r.y)/src.dy)
        if (slot-1)%group.columns < x or slot <= y*group.columns then return end
        slot = slot-x-y*group.columns
        if dst.kind == r.kind and slot == r.slot then return end
        local here = l[dst.kind][slot]
        if here.id and here.index ~= r.index then return end
    end
    local status = Bags.drop(ui.state, r.kind, r.slot, dst.kind, slot, true)
    local area = tile(group, slot, r.id)
    area.invalid = status ~= "moved"
    if area.invalid then return area, "Passt hier nicht" end
    return area, dst.id == r.id and "Stapeln" or dst.id and "Tauschen" or "Verschieben"
end

return Grid
