-- Where everything lies in the window of a trade: the own bags on the left, next to them both sides of the table. Every
-- place that can be clicked is a cell, so the arrow keys reach it as well.
local Bags = require("games.linden.economy.bags")
local Carried = require("games.linden.economy.carried")
local Grid = require("games.linden.economy.ui.grid")
local Inbox = require("games.linden.trade.inbox")
local Layout = require("games.linden.economy.ui.layout")
local Places = require("games.linden.economy.ui.places")
local most = require("games.linden.trade.side").most
local box = Layout.box

local function column(l, kind, side, x, y, width, height)
    local area, head, pad = box(x, y, width, height), l.small and 34 or 54, l.small and 4 or 9
    local step = (height - head) / most
    area.head, area.pad, area.rows = head, pad, {}
    for i, row in ipairs(side.rows) do
        local r = box(x + pad, y + head + (i - 1) * step, width - 2 * pad, step - (l.small and 2 or 4))
        for name, value in pairs(row) do r[name] = value end
        r.kind, area.rows[i] = kind, l:add(r)
    end
    return area
end

-- How many units of a thing lie on the table. A bag takes everything inside along.
local function laid(trade, state, r)
    if not r.id then return end
    for _, row in ipairs(trade.mine.rows) do
        if row.key == r.kind and row.slot == r.slot then return row.count end
        local bag = Carried.container(state, row.key)
        local thing = bag and bag.slots[row.slot]
        if thing and thing.slots and (thing.key == r.kind
            or Bags.each(thing, function(inner) return inner.slots and inner.key == r.kind end)) then return r.count end
    end
end

-- Whether the own person has nothing to confirm yet.
local function early(trade)
    local bare = #trade.mine.rows + #trade.theirs.rows + trade.mine.cash + trade.theirs.cash == 0
    return not trade.mine.ready and (bare or not Inbox.settled(trade))
end

local function button(l, kind, r)
    r.kind = kind
    l[kind] = l:add(r)
end

-- The buttons come first, so their numbers stay the same while rows come and go below the cursor of the keys.
return function(ui)
    local l, trade = Layout.new(4, false, true), ui.trade
    local top, bottom = l.y + l.bar + (l.small and 7 or 18), l.note - (l.small and 14 or 26)
    local left, gap = l.width * (l.small and .42 or .43), l.small and 6 or 12
    local right = l.x + left + 2 * gap
    local width, height = (l.x + l.width - right - gap) / 2, bottom - top - l.bar - gap
    local leave = l.small and 118 or 170
    l.titleY = l.y + l.bar / 2
    l.status = box(right + width + gap, bottom - l.bar, width, l.bar)
    button(l, "confirm", box(right, bottom - l.bar, width, l.bar))
    l.confirm.off = early(trade)
    button(l, "abort", box(l.x + l.width - leave, l.y, leave, l.bar))
    local foot = l.small and 25 or 42
    button(l, "cash", box(right, top + height - foot, width, foot))
    if ui.state then
        local tray = Places.tray(ui, l, l.x, top, left)
        Grid.fields(ui, l, l.x, top + tray, left, bottom - top - tray)
        for _, r in ipairs(l.cells) do r.laid = laid(trade, ui.state, r) end
    end
    l.mine = column(l, "mine", trade.mine, right, top, width, height - foot)
    l.theirs = column(l, "theirs", trade.theirs, right + width + gap, top, width, height - foot)
    l.credit = box(right + width + gap, top + height - foot, width, foot)
    return l
end
