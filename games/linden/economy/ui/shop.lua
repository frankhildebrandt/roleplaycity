local Cart = require("games.linden.economy.cart")
local Goods = require("games.linden.economy.goods")
local Layout = require("games.linden.economy.ui.layout")
local Luggage = require("games.linden.economy.luggage")
local Market = require("games.linden.economy.ui.market")
local Places = require("games.linden.economy.places")
local Record = require("games.linden.economy.record")
local Shop = {}
Shop.draw = require("games.linden.economy.ui.receipt")

function Shop.active(ui)
    if ui.page.kind == "checkout" then return true end
    local site = Places[ui.here]
    return ui.page.kind == "locality" and site and #site.stock > 0 and not (ui.here == "motel" and ui.state.locker)
end

-- The counter of a shop that a business runs, as the server last described it.
local function till(ui)
    return ui.inbox and ui.inbox.tills[ui.here]
end

-- How many pieces are left, if the shop has a store.
local function left(ui, id)
    return till(ui) and till(ui).left[id]
end

function Shop.add(ui, id)
    if till(ui) and not till(ui).open then ui.note = "Hier bedient gerade niemand." return end
    if left(ui, id) and (ui.cart[id] or 0) >= left(ui, id) then
        ui.note = left(ui, id) == 0 and "Ausverkauft." or "Mehr ist nicht mehr da."
        return
    end
    if id == "locker" and ui.state.locker then ui.note = "Gehört dir bereits." return end
    local count = ui.cart[id] or 0
    if count >= (Goods[id] and Luggage.stack or 1) then ui.note = "Höchstmenge im Korb erreicht." return end
    if Goods[id] and Goods[id].script and count >= Cart.scripts(ui.state, id) then
        ui.note = count == 0 and "Dafür brauchst du ein Rezept der Klinik." or "Dafür reichen deine Rezepte nicht."
        return
    end
    ui.cart[id], ui.note = count+1, nil
end

function Shop.remove(ui, id, all)
    local count = ui.cart[id] or 0
    ui.cart[id] = not all and count > 1 and count-1 or nil
    ui.note = nil
end

local function button(l, kind, r)
    r.kind = kind
    l[kind] = l:add(r)
end

local function review(ui, l)
    local m, g, h = l.main, l.gap, l.bar
    local top = m.y + (l.small and 41 or 68)
    local step = math.min((m.y+m.h-top)/2, h*2.7)
    button(l, "cancel", Layout.box(l.side.x+g, l.side.y+l.side.h-h-g, l.side.w-2*g, h))
    if ui.page.full then
        ui.hint = "Reduziere den Einkauf oder schaffe unter Taschen Platz."
        return
    end
    button(l, "cash", Layout.box(m.x, top, m.w, step-g))
    if ui.here ~= "gaengeviertel" then button(l, "bank", Layout.box(m.x, top+step, m.w, step-g)) end
end

local function stock(ui, l, site)
    local m, g, n = l.main, l.gap, #site.stock
    local header = l.small and 30 or 43
    local columns = n == 1 and 1 or 2
    local step = (m.w+g)/columns
    local height = (m.h-header+g)/math.ceil(n/columns)
    l.stock = {}
    for i, id in ipairs(site.stock) do
        local x = m.x + (i-1)%columns*step
        local y = m.y + header + math.floor((i-1)/columns)*height
        local width = i == n and n%2 == 1 and m.w or step-g
        local r = Layout.box(x, y, width, height-g)
        r.kind, r.id, r.count, r.owned = "stock", id, 1, id == "locker" and ui.state.locker ~= nil
        r.name, r.description, r.price = Market.offer(id)
        r.left, r.closed = left(ui, id), till(ui) ~= nil and not till(ui).open
        l.stock[i] = l:add(r)
    end
    if site.bank then
        local w = l.small and 98 or 136
        button(l, "service", Layout.box(m.x+m.w-w, m.y, w, header-g))
    end
    if l.units > 0 then
        local s = l.side
        local w, y = (s.w-3*g)*.4, s.y+s.h-l.bar-g
        button(l, "clear", Layout.box(s.x+g, y, w, l.bar))
        button(l, "review", Layout.box(s.x+2*g+w, y, s.w-3*g-w, l.bar))
    end
end

function Shop.layout(ui, l)
    local site, s, g = Places[ui.here], l.side, l.gap
    l.reviewing = ui.page.kind == "checkout"
    ui.title = l.reviewing and "Einkauf prüfen" or site.name
    ui.hint = l.reviewing and "Erst die Wahl der Zahlungsart schließt den Kauf ab."
        or till(ui) and not till(ui).open and "Gerade ist niemand vom Betrieb im Dienst."
        or "In den Korb ziehen oder anklicken · Rechtsklick im Korb entfernt die Zeile"
    l.total, l.units = Cart.total(ui.cart)
    if l.reviewing then review(ui, l) else stock(ui, l, site) end
    l.basket = Layout.box(s.x, s.y, s.w, s.h-l.bar-2*g)
    l.totalY = s.y+s.h-l.bar-2*g-(l.small and 17 or 31)
    local top = s.y + (l.small and 39 or 64)
    local step = math.min(l.small and 60 or 84, (l.totalY-top-(l.small and 22 or 42))/math.max(4, #site.stock))
    l.lines = {}
    for _, id in ipairs(site.stock) do
        local count = ui.cart[id]
        if count then
            local r = Layout.box(s.x+g, top+#l.lines*step, s.w-2*g, step)
            r.kind, r.id, r.count = "line", id, count
            r.name, r.description, r.price = Market.offer(id)
            l.lines[#l.lines+1] = r
            if not l.reviewing then l:add(r) end
        end
    end
end

function Shop.press(ui, r)
    local kind = r.kind
    if kind == "stock" then return Shop.add(ui, r.id) end
    if kind == "line" then return Shop.remove(ui, r.id) end
    if kind == "clear" then ui.cart = {} return end
    if kind == "service" then return ui:select(2) end
    if kind == "review" then
        ui:open("checkout")
        local draft = Record.decode(Record.encode(ui.state))
        ui.page.full = not (Cart.redeem(draft, ui.cart) and Cart.plan(draft, Places[ui.here].stock, ui.cart))
        return
    end
    if kind == "cancel" then return ui:back() end
    if kind == "bank" or kind == "cash" then
        if ui.state[kind] < Cart.total(ui.cart) then ui.note = "Guthaben reicht nicht." return end
        ui:send(Cart.order(ui.here, ui.cart, kind))
    end
end

return Shop
