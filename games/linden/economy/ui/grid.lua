local Bags = require("games.linden.economy.bags")
local Carried = require("games.linden.economy.carried")
local Closure = require("games.linden.editor.coat_closure")
local Goods = require("games.linden.economy.goods")
local Hotbar = require("games.linden.economy.ui.hotbar")
local Layout = require("games.linden.economy.ui.layout")
local Luggage = require("games.linden.economy.luggage")
local Moves = require("games.linden.economy.moves")
local Pawn = require("games.linden.economy.pawn")
local Offer = require("games.linden.trade.offer")
local Places = require("games.linden.economy.ui.places")
local Space = require("games.linden.economy.space")
local Tiles = require("games.linden.economy.ui.tiles")
local Grid = {draw = Tiles.draw, field = Tiles.field}

local function tile(group, slot, good)
    local x, y = (slot-1)%group.columns, math.floor((slot-1)/group.columns)
    local w = math.min(good and good.w or 1, group.columns-x)
    local h = math.min(good and good.h or 1, group.rows-y)
    return Layout.box(group.x+x*group.dx, group.y+y*group.dy, w*group.dx-group.gap, h*group.dy-group.gap)
end

-- The open container. It falls back to the pockets once its bag is gone or out of reach.
local function opened(ui)
    local bag, root = Carried.container(ui.state, ui.container)
    if not bag or root == "locker" and ui.here ~= "motel" then
        ui.container = "pocket"
        return ui.state.pocket
    end
    return bag
end

-- The fields of the open container inside of an area, under its caption.
function Grid.fields(ui, l, x, y, width, height)
    local bag = opened(ui)
    local kind, head = Luggage[bag.id], l.small and 23 or 36
    local gap = l.small and 2 or 4
    local top = y + head
    local dy = math.min((height-head+gap)/kind.rows, l.small and 44 or 74)
    local dx = math.min((width+gap)/kind.columns, dy*1.25)
    dy = math.min(dy, dx*1.3)
    local group = {
        bag = bag, name = bag.id == "cupboard" and ui.shelf and ui.shelf.name or kind.name,
        kind = kind, columns = kind.columns, rows = kind.rows, gap = gap, dx = dx, dy = dy, cells = {},
        x = x + (width-kind.columns*dx+gap)/2, y = top, captionX = x, captionY = y+head*.42, width = width,
    }
    local map = Space.map(bag)
    l.group, l.slots = group, {}
    for slot = 1, Space.count(bag) do
        local thing = bag.slots[slot]
        if not map[slot] or map[slot] == slot then
            local r = tile(group, slot, thing and Goods[thing.id])
            r.kind, r.slot, r.thing, r.dx, r.dy = bag.key, slot, thing, dx, dy
            if thing then r.id, r.key, r.count = thing.id, thing.key, thing.count or 1 end
            group.cells[#group.cells+1], l.slots[slot] = l:add(r), r
        end
    end
    for slot, anchor in pairs(map) do l.slots[slot] = l.slots[anchor] end
end

function Grid.layout(ui, l)
    ui.title, ui.hint = "Inventar", Pawn.open(ui.here) and "Verkaufen per Rechtsklick oder Eingabe auf den Gegenstand"
        or "Ziehen zum Umpacken · Rechtsklick oder Eingabe für Aktionen"
    local m, gap = l.main, l.gap
    local width = l.small and 150 or l.side.w
    l.jacket = Layout.box(l.x+l.width-width, l.titleY-l.bar/2, width, l.bar)
    if ui.editor.sheet and not ui.editor.sheet.duty then
        l.jacket.label = Closure.label(ui.editor.draft)
    end
    local h = math.min(l.small and 42 or 86, (m.w-7*gap)/8, m.h*.16)
    local y = m.y + m.h - h
    l.quickY = y - (l.small and 11 or 20)
    local wide, high = l.small and 104 or 150, l.small and 19 or 32
    l.deal = Offer.open(ui) and Layout.box(m.x+m.w-wide, l.quickY-high/2, wide, high)
    local height = l.quickY - m.y - (l.small and 11 or 20)
    local list = l.small and 128 or math.min(230, m.w*.27)
    Places.layout(ui, l, list, height)
    Grid.fields(ui, l, m.x+list+2*gap, m.y, m.w-list-2*gap, height)
    l.quick = Hotbar.row(ui.state, m.x, y, m.w, h, gap)
    for _, cell in ipairs(l.quick) do l:add(cell) end
end

-- Try a move on a copy. The server checks the same rules again.
function Grid.try(ui, r, to, slot)
    local draft = Carried.copy(ui.state)
    if r.kind ~= "ground" then return Moves.drop(draft, r.kind, r.slot, to, slot) end
    local target = Carried.container(draft, to)
    return target and Moves.lift(draft, {id = r.id, key = r.key, slots = {}}, target, slot) or "missing"
end

local function fits(status)
    return status == "moved" or status == "lifted"
end

-- Keep the grabbed end under the cursor. Over another article, snap to it for a swap, a stack or its bag.
local function field(ui, l, r, dst, mx, my)
    local group, slot = l.group, dst.slot
    local own = dst.kind == r.kind and dst.slot == r.slot
    if not dst.id or own then
        local drag = ui.drag
        slot = slot + math.floor((mx-dst.x)/group.dx) + math.floor((my-dst.y)/group.dy)*group.columns
        local x = r.dx and math.floor((drag.x-r.x)/r.dx) or 0
        local y = r.dy and math.floor((drag.y-r.y)/r.dy) or 0
        if (slot-1)%group.columns < x or slot <= y*group.columns then return end
        slot = slot-x-y*group.columns
        if own and slot == r.slot then return end
    end
    return slot, dst.id and not own and dst
end

local texts = {
    unfit = "Passt dort nicht hinein", heavy = "Zu schwer", full = "Kein Platz", hands = "Hände voll",
    missing = "Tasche zuerst öffnen",
}

local function describe(r, over, status)
    if not fits(status) then return texts[status] or "Passt hier nicht" end
    if r.kind == "ground" then return over and "Hineinlegen" or "Aufheben" end
    if not over then return "Verschieben" end
    if over.key and Bags.accepts(over.thing, r.id) then return "Hineinlegen" end
    return over.id == r.id and Goods[r.id].stack and "Stapeln" or "Tauschen"
end

-- The place below the cursor while something is dragged, with what would happen there.
function Grid.target(ui, l, r, dst, mx, my)
    if dst.row and dst.kind ~= "worn" then
        if dst.key == r.key and r.key or dst.key == r.kind then return end
        local status = Grid.try(ui, r, dst.key, 0)
        return setmetatable({to = dst.key, at = 0, invalid = not fits(status)}, {__index = dst}),
            fits(status) and "In: " .. dst.name or describe(r, dst, status)
    end
    local slot, over = dst.slot, dst.id and dst
    if dst.row then
        if r.kind == "worn" and r.slot == slot then return end
    else
        slot, over = field(ui, l, r, dst, mx, my)
        if not slot then return end
    end
    local to = dst.row and "worn" or l.group.bag.key
    local status = Grid.try(ui, r, to, slot)
    local area = dst.row and {row = dst} or tile(l.group, slot, over and Goods[over.id] or Goods[r.id])
    area.kind, area.id, area.to, area.at, area.invalid = to, r.id, to, slot, not fits(status)
    return area, describe(r, over, status)
end

return Grid
