local Bags = require("games.linden.economy.bags")
local Fixture = require("tests.economy.fixture")
local Kit = require("tests.luggage")
local Inventory = require("games.linden.economy.ui")
local Needs = require("games.linden.economy.needs")
local Record = require("games.linden.economy.record")
local Shortcuts = require("games.linden.economy.shortcuts")
local Shop = require("games.linden.economy.ui.shop")

-- A single-density display can render the real inventory at two pixels per logical point.
local function retina(ui, size, path)
    local original = window.size
    local w, h = unpack(size)
    window.resize(2*w, 2*h)
    window.begin()
    local pw, ph = window.renderSize()
    assert(pw == w*2 and ph == h*2 and not window.visible())
    window.size = function() return w, h end
    overlay.push(0, 0, 2)
    ui:draw()
    overlay.pop()
    window.size = original
    assert(window.screenshot(path .. "-2x.png"))
    window.finish()
    window.resize(w, h)
end

-- Use private in-memory characters, without connecting to a running game or opening a local save.
return function(client, game)
    local f = Fixture.new()
    local me, inbox = f:join(1, "Nora")
    local peer = f:join(2, "Emil")
    me.x, me.z, peer.x, peer.z = 0, 5, 1, 5
    f:send(me, "offer 2")
    f:send(peer, "agree " .. me.number)
    local session = {game = game, managed = true, id = 1, count = 1, players = {me}, inbox = inbox, world = f.sim.world}
    session.profile = game.characters.parse(game.characters.packet(me, "ready"))
    function session:action(action) f:send(me, action:sub(5)) end
    client.session = session
    local editor = client.editor
    editor:sync(session)
    window.limit(0)
    local original, mouse, press, button = input
    input = {
        position = function() return mouse and mouse.cx or 0, mouse and mouse.cy or 0 end,
        pressed = function(code) return code == press end, wheel = function() return 0 end,
        mouse = function(index) return index == button end, clicked = function(index) return index == button end,
        command = function() return false end,
    }
    for _, size in ipairs({{1280, 800}, {560, 420}}) do
        window.resize(unpack(size))
        local function draw(name)
            client.actors:update(session.players, 1)
            local path = "build/economy-" .. name .. "-" .. size[1]
            client:render(1, path .. ".png")
            assert(not window.visible())
            if arg[3] == "retina" and editor.inventory and window.renderSize() == size[1] then
                retina(editor.inventory, size, path)
            end
        end
        local e = Record.new()
        me.economy, inbox.warning, inbox.shortcut = e, nil, nil
        e.hunger, e.thirst, e.effect, e.remaining = 1560, 3200, "beer", 85
        f:visit(me, "shop")
        client:action("sheet")
        draw("sheet")
        local ui = Inventory.new(editor)
        editor.inventory = ui
        local function view()
            ui.request = "view"
            editor:sync(session)
        end
        local function drag(src, dst, name)
            mouse, button = src, 0
            ui:control()
            mouse = dst
            ui:control()
            assert(ui.drag and ui.drag.moved)
            draw(name)
            button, mouse, ui.drag = nil, nil, nil
        end
        view()
        draw("store")
        f:visit(me, "pizzeria")
        view()
        ui.cart = {sturmflut = 1, moewenrot = 1}
        draw("pizzeria")
        f:visit(me, "lindwurm")
        view()
        ui.cart = {bandage = 2, salve = 1}
        draw("pharmacy")
        Kit.pack(e, {painscript = 1, germscript = 1, seeruhscript = 2, windstillescript = 1, tiefblauscript = 1})
        view()
        ui.cart = {tablets = 1, antibiotic = 1, seeruh = 2, windstille = 1, tiefblau = 1}
        draw("prescriptions")
        f:visit(me, "tansy")
        view()
        draw("tansy")
        Kit.wear(e, "back", nil)
        view()
        f:visit(me, "klintvane")
        view()
        ui.cart = {knife = 1, bat = 1, crowbar = 1, pistol = 1}
        draw("outfitter")
        f:visit(me, "shop")
        view()
        ui.cart = {apple = 3, water = 1, bread = 2}
        local l = ui:layout()
        drag(l.stock[4], l.basket, "basket-drag")
        ui.cart.pack = 1
        draw("basket")
        Shop.press(ui, ui:layout().review)
        assert(not ui.page.full)
        draw("checkout")
        ui:select(4)
        ui.cart = {apple = 8, water = 8, bread = 8}
        Shop.press(ui, ui:layout().review)
        assert(ui.page.full)
        draw("full")
        ui.cart = {}
        ui:select(1)
        draw("start")
        e.pocket = Kit.fill("pocket", {water = 1, apple = 2, bread = 1, pastry = 1, smokespindle = 1})
        local pack = Kit.pack(e, {coffee = 1, stew = 1, beer = 1, spirit = 1, spark = 1, tide = 3, moewenrot = 1, shopping = 1})
        Kit.wear(e, "hip", Kit.fill("holster", {pistol = 1}))
        Kit.wear(e, "left", Kit.fill("suitcase", {bread = 2, knife = 1}))
        Kit.wear(e, "right", Bags.article("coffee"))
        e.locker = Kit.fill("locker", {apple = 3, beer = 4, haze = 2, sports = 1})
        e.quick = {"water", "bread", "apple", [5] = "coffee", [6] = "pastry", [8] = "stew"}
        view()
        draw("bag")
        local draft = editor.draft
        editor.draft = require("games.linden.character.look").neutral()
        editor.draft.outfit, editor.draft.coat, editor.draft.top = 8, 79, 23
        assert(ui:layout().jacket.label == "Jacke schließen")
        draw("jacket")
        editor.draft = draft
        inbox:receive("econ note criticalthirst")
        draw("warning")
        inbox.warning = nil
        l = ui:layout()
        drag(l.slots[1], l.quick[4], "bind")
        drag(l.slots[1], l.places.back, "stow")
        drag(l.slots[1], l.places.hip, "blocked")
        mouse, button = l.slots[1], 1
        ui:control()
        assert(ui.menu)
        draw("menu")
        mouse, button, ui.menu = nil, nil, nil
        ui:look({key = pack.key})
        draw("pack")
        ui:select(1)
        ui:look({key = Kit.worn(e, "left").key})
        draw("suitcase")
        local function lie(id, x, z, goods)
            local bag = Kit.fill(id, goods)
            assert(not f.sim.service.ground:book(me, e, bag.key, {x = x, z = z, yaw = .4, floor = 0}, bag))
            return bag.key
        end
        local found = lie("sports", me.x - .6, me.z + .5, {water = 2, bat = 1, apple = 8})
        lie("food", me.x + .5, me.z + .6, {burger = 1, cola = 1})
        f.sim.service:look()
        view()
        ui:look({key = found, kind = "ground"})
        editor:sync(session)
        assert(ui.container == found)
        draw("ground")
        drag(ui:layout().slots[1], ui:layout().places.pocket, "take")
        f:visit(me, "motel")
        view()
        ui.container = "locker"
        draw("locker")
        f:visit(me, "shop")
        view()
        ui:select(1)
        ui:select(2)
        ui.recipient, ui.verb, ui.amount = inbox.contacts[peer.number], "wire", "28,45"
        ui:open("review")
        draw("payment")
        editor:finish()
        press = string.byte("3")
        Shortcuts.control(me, inbox, client.dispatch)
        press = nil
        assert(inbox.shortcut.status == "started")
        draw("shortcut")
        me.economy.thirst = Needs.thirst - 1
        f:advance(1)
        draw("recovery")
        f:advance(Needs.recovery)
        local pw, ph = window.renderSize()
        print(("PASS inventory at %d x %d (%d x %d px)"):format(size[1], size[2], pw, ph))
        if arg[3] == "retina" and pw == size[1] then
            print(("PASS simulated 2x at %d x %d px"):format(pw*2, ph*2))
        end
    end
    input = original
end
