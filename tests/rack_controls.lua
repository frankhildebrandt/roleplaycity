local Article = require("games.linden.closet.article")
local Basics = require("games.linden.closet.basics")
local Closet = require("games.linden.closet")
local Editor = require("games.linden.editor")
local Layout = require("games.linden.editor.layout")
local Look = require("games.linden.character.look")
local Piece = require("games.linden.closet.piece")
local Shops = require("games.linden.closet.catalog")
local Slots = require("games.linden.editor.slots")
local Tiles = require("games.linden.editor.wardrobe_tiles")
local hitboxes = require("tests.hitboxes")

local previous, size, focused = input, window.size, window.focused
local event, editor = {}, nil
input = setmetatable({
    pressed = function(k) return event.key == k end, repeated = function() return false end,
    down = function() return false end, mouse = function() return false end, delta = function() return 0, 0 end,
    clicked = function(button) return button == 0 and event.click end, wheel = function() return event.wheel or 0 end,
    position = function() return event.x or 0, event.y or 0 end, command = function() return false end,
    codepoint = function() return table.remove(event.text or {}, 1) or 0 end,
}, {__index = previous})
window.focused = function() return true end

local function send(action)
    event = action
    editor:control(1 / 60)
end

local function press(k) send({key = k}) end
local function click(area) send({x = area.cx, y = area.cy, click = true}) end
local function layout() return hitboxes(editor:layout()) end

-- The owner's client as the editor sees it. Requests are collected instead of being sent.
local session
local function open(look, closet, site)
    local player = {x = 0, z = 0, state = {look = Look.encode(look)}}
    if site then player.x, player.z = site.origin.x, site.origin.z - 5 end
    session = {id = 1, managed = true, players = {player}, sent = {}, inbox = {closet = closet},
        profile = {status = "saved", code = player.state.look, created = true, name = "Mika", age = 30}}
    function session:action(data) self.sent[#self.sent + 1] = data end
    editor = Editor.new({name = "Mika", hidden = true}, {})
    editor:sync(session)
    editor:open(player, not site)
end

local function basics(body)
    local look = Look.neutral()
    look.body = body
    return Basics.dress(look, function() return 1 end)
end

-- Walk through every place. Whatever is not worn there can be put on, taken off and undone.
local function tour(goods)
    for _, slot in ipairs(Slots) do
        editor:visit(slot)
        local l, rack = layout(), editor.rack
        assert(l.gear[slot.index].selected and #l.cards <= rack.capacity and #rack.items == rack:count(slot))
        goods = goods + #rack.items
        for place = 1, math.max(1, #l.places) do
            if l.places[place] then click(layout().places[place]) end
            for i in ipairs(layout().cards) do
                local before, item = Look.encode(editor.draft), rack.items[rack.first + i - 1]
                local worn = rack:wears(item)
                click(layout().cards[i])
                assert(rack:wears(item) == not worn, item.name)
                layout()
                press(string.byte("Z"))
                assert(Look.encode(editor.draft) == before)
            end
        end
        local seen = 0
        while rack.first + rack.capacity <= #rack.items do
            local first = rack.first
            click(layout().next)
            assert(rack.first == first + rack.capacity)
            layout()
            seen = seen + 1
        end
        for _ = 1, seen do click(layout().previous) end
        assert(rack.first == 1)
    end
    return goods
end

-- Pay for a new outfit, answer like the server and send the outfit once everything hangs in the closet.
local function buy(site)
    local look = basics(2)
    open(look, Closet.from(Look.encode(look), "grundton"), site)
    local rack = editor.rack
    for _, slot in ipairs({5, 20}) do
        editor:visit(Slots[slot])
        local item
        for _, candidate in ipairs(rack.items) do
            if not rack:wears(candidate) then item = item or candidate end
        end
        rack:toggle(item)
    end
    local orders = editor:orders()
    assert(#orders == 2 and orders[1].price > 0)
    local total = orders[1].price + orders[2].price
    editor:save()
    local till = editor.form
    editor:sync(session)
    assert(session.sent[1] == "app econ view")
    local revision = 7
    local function reply(status, bank)
        session.inbox.economy = {status = status, state = {revision = revision, cash = 0, bank = bank}}
        editor:sync(session)
    end
    reply("ready", total - 1)
    press(key.enter)
    assert(till.note and not till.buying and #session.sent == 1)
    till.account.bank = total
    press(key.enter)
    press(key.enter)
    editor:sync(session)
    editor:sync(session)
    assert(#session.sent == 2 and session.sent[2] == ("app econ 7 buy bank %d %s"):format(orders[1].price, orders[1].id))
    revision = 8
    reply("dressed", total)
    editor:sync(session)
    assert(#session.sent == 3 and session.sent[3]:match("^app econ 8 buy bank "))
    revision = 9
    reply("funds", 0)
    assert(till.note and not till.buying and #till.orders == 1 and editor.active)
    till.account.bank = total
    press(key.enter)
    editor:sync(session)
    reply("dressed", 0)
    editor:sync(session)
    editor:sync(session)
    assert(not editor.form and session.sent[#session.sent] == "ch:" .. Look.encode(editor.draft))
end

-- One click tries on a whole set. The till sells it as a single order.
local function suit(site)
    local look = basics(1)
    open(look, Closet.from(Look.encode(look), "grundton"), site)
    local rack = editor.rack
    layout()
    press(string.byte("G"))
    assert(rack.open and rack:heading() == "Sets" and #layout().places == 0 and #rack.items == #rack.sets)
    for i, item in ipairs(rack.items) do
        assert(rack:price(item) > 0)
        rack:toggle(item)
        assert(rack:wears(item), item.name)
        local orders = editor:orders()
        assert(#orders == 1 and orders[1].id == rack.sets[i].id and orders[1].price == rack:price(item), item.name)
        rack:toggle(item)
        assert(#editor:orders() == 0)
    end
    click(layout().sets)
    assert(not rack.open and rack:heading() == rack.slot.name)
end

-- Fit choices stay free and never change which pieces belong to the wearer.
local function fitting(body)
    local look = basics(body)
    look.bra, look.top, look.outfit = 5, 101, 8
    local closet = Closet.from(Look.encode(look), "grundton")
    open(look, closet)
    for _, row in ipairs({{12, "braLift", 1}, {12, "braGather", 2}, {8, "corsetFit", 1}}) do
        local section, field, index = unpack(row)
        editor:visit(Slots.of(section))
        for i = 1, Look.limits[field] do
            local button = layout().manners[index]
            assert(button.field == field)
            click(button)
            assert(editor.draft[field] == i % Look.limits[field] + 1, field)
            assert(Closet.accepts(closet, look, editor.draft))
            assert(Look.decode(Look.encode(editor.draft))[field] == editor.draft[field])
        end
        click(layout().reset)
        assert(#layout().manners == 0)
        press(string.byte("Z"))
    end
    assert(Look.encode(look) == Look.encode(editor.draft))
end

-- Every kind of piece gets its picture. Rails name a piece by its content, catalogues by the number of its cut.
local function pictures()
    local framing, drawn, pen = require("games.linden.editor.framing"), {}, overlay
    local tile, avatar = framing.tile, require("games.linden.avatar")
    local animate = avatar.animate
    avatar.animate = function() end
    framing.tile = function(preview) drawn[#drawn + 1] = preview.view end
    overlay = setmetatable({}, {__index = function() return function() end end})
    local look, goods = basics(2), {}
    for _, kind in ipairs(require("games.linden.closet.kinds")) do
        for _, article in pairs(Shops.articles) do
            if article.kind == kind then goods[#goods + 1] = article break end
        end
    end
    goods[#goods + 1] = Article.list("nadeloehr", "Schnürung", {briefs = 14, briefsColor = 3}, 20)[1]
    open(look, goods)
    local count, area = 0, Layout.rect(0, 0, 90, 120)
    for _, slot in ipairs(Slots) do
        editor:visit(slot)
        for _, item in ipairs(editor.rack.items) do
            Tiles.draw(editor.rack:photo(item), nil, area, item.content, {})
            count = count + 1
        end
    end
    framing.tile, avatar.animate, overlay = tile, animate, pen
    assert(count == #goods and #drawn == count)
    for _, view in ipairs(drawn) do
        if view == "briefsBack" then return end
    end
    error("The open backs are shown from the front")
end

local shop
for _, site in ipairs(require("games.linden.island.venues")) do
    if site.id == "zweitfaden" then shop = site end
end
for _, dimensions in ipairs({{560, 420}, {800, 600}, {1280, 720}, {1920, 1080}}) do
    window.size = function() return unpack(dimensions) end
    for body = 1, 2 do
        fitting(body)
        local closet = {}
        for _, article in ipairs(Basics) do closet = Closet.with(closet, article) end
        open(basics(body), closet)
        assert(editor.mode == "sheet" and tour(0) == #Basics)
        open(basics(body), closet, shop)
        assert(editor.mode == "shop" and tour(0) > 50)
        open(Look.neutral(), {})
        assert(tour(0) == 0)
    end
end
pictures()
buy(shop)
for _, site in ipairs(require("games.linden.klint.stores")) do
    if site.service == "shop" then suit(site) end
end
input, window.size, window.focused = previous, size, focused
print("PASS rack | every place in four window sizes, trial, undo, pages and till")
