local Draw = require("games.linden.creations.draw")
local Fields = require("games.linden.creations.fields")
local Fixture = require("tests.admin.fixture")
local Gear = require("games.linden.gear")
local Inventory = require("games.linden.economy.ui")
local Kit = require("tests.luggage")
local Menu = require("games.linden.admin.menu")
local Protocol = require("engine.protocol")
local Shelf = require("tests.creations.shelf")
local Signs = require("games.linden.creations.signs")
local articles = {
    {"Werbetasse", "Mit Möwe, aus dem Café Linde. Wer sie mitbringt, zahlt weniger.", 320, 1, 1, false, "can", "blue", "Modell mit Henkel?"},
    {"Flugblatt Hafenfest", "Samstag ab 18 Uhr am Kai. Musik, Fisch und Feuerwerk.", 5, 1, 1, true, "paper", "yellow", ""},
    {"Seekiste der Anneliese", "Schwer, salzig und verschlossen. Den Schlüssel hat angeblich der Hafenmeister.", 6000, 4, 3, false, "box", "brown",
     "Soll aufgehen und drei Dinge enthalten. Modell wie die Kisten an der Werft, nur mit Eisenbändern."},
    {"Siegelring", "", 20, 1, 1, false, "gem", "red", ""},
}

-- Draw the tab, the inventory and a figure with a created article, in the usual sizes and the smallest one.
return function(client, game)
    local f, me, inbox, server = Fixture(nil, Shelf.new())
    local session = {game = game, managed = true, id = 1, count = 1, players = {me}, inbox = inbox}
    session.profile = game.characters.parse(game.characters.packet(me, "ready"))
    function session:action(data)
        f.sim.tick = f.sim.tick + 15
        server:receive(me.id, Protocol.events, data)
    end
    client.session = session
    client.editor:sync(session)
    client.world.environment = game.environment.preview(16.5, 7254)
    local hud = client.hud
    window.limit(0)
    for _, a in ipairs(articles) do
        f:admin(me, "goods new " .. Fields.write({name = a[1], text = a[2], grams = a[3], w = a[4], h = a[5], stack = a[6], sign = a[7],
            color = a[8], state = "open", note = a[9]}), "created")
    end
    me.economy.pocket = Kit.fill("pocket", {water = 1, apple = 1})
    for _, id in ipairs({"neuaac", "neuaaa", "neuaab", "neuaab", "neuaab"}) do
        f:admin(me, ("item %d %s"):format(me.economy.revision, id), "added")
    end
    me.economy.pocket.slots[32] = {id = "neudat", count = 1}
    f:admin(me, "goods retire 2051 1", "withdrawn")
    f:admin(me, "goods edit 2049 1 " .. Fields.write({name = "Flugblatt Hafenfest", text = articles[2][2], grams = 5, w = 1, h = 1, stack = true,
        sign = "paper", color = "yellow", state = "planned", note = ""}), "edited")
    me.x, me.z, me.yaw = -0.5, 6.35, 2.6
    client.camera.pitch, client.camera.yaw, client.camera.zoom = 0.075, 0, 2.6
    local function view() return client.style.view(client) end
    local mouse, press
    local original = input
    input = {
        position = function() return mouse and mouse.cx or 0, mouse and mouse.cy or 0 end,
        pressed = function(code) return code == press end, repeated = function() return false end, down = function() return false end,
        mouse = function() return false end, clicked = function() return false end, wheel = function() return 0 end,
        codepoint = function() return 0 end, command = function() return false end,
    }
    local focused = window.focused
    window.focused = function() return true end
    os.ensureDirectory("build/creations")
    for _, size in ipairs({{1280, 800}, {800, 600}, {560, 420}}) do
        window.resize(unpack(size))
        local function draw(name)
            client.actors:update(session.players, 1)
            client:render(clock.now())
            client:render(clock.now(), ("build/creations/%s-%d.png"):format(name, size[1]))
        end
        hud.device, hud.app = "admin", "admin"
        hud.admin = Menu.new(hud, view())
        local menu = hud.admin
        menu:sync(view())
        menu:select(6)
        local function hit(code)
            press = code
            menu:control(view())
            press = nil
            menu:control(view())
            menu:control(view())
        end
        hit()
        local self = menu.articles
        self.index = 2
        draw("liste")
        hit(key.enter)
        assert(self.page == "item" and self.item.name == "Seekiste der Anneliese")
        draw("seite")
        self.index = 3
        hit(key.enter)
        assert(self.confirm)
        draw("rueckfrage")
        hit(key.escape)
        self.index = 2
        hit(key.enter)
        assert(self.page == "form")
        self.index = 2
        draw("bearbeiten")
        hit(key.escape)
        hit(key.escape)
        self.index = #Draw.entries(self) - 1
        hit(key.enter)
        self.form.name.value, self.index = "Laterne", 7
        draw("anlegen")
        hit(key.escape)
        self.index = #Draw.entries(self)
        hit(key.enter)
        self.index = 2
        draw("protokoll")
        hit(key.escape)
        menu:select(2)
        draw("inventar")
        hud:dismiss()
        me.economy.worn.slots[4] = {id = "neuaaa", count = 1}
        Gear.update(me)
        draw("hand")
        me.economy.worn.slots[4] = nil
        Gear.update(me)

        -- The same pieces in the bags of their owner.
        local editor = client.editor
        client:action("sheet")
        local ui = Inventory.new(editor)
        editor.inventory = ui
        ui.request = "view"
        editor:sync(session)
        local function point(id)
            for _, r in ipairs(ui:layout().group.cells) do if r.id == id then mouse = r end end
        end
        point("neuaac")
        draw("tasche")
        require("games.linden.economy.ui.menu").open(ui, mouse, mouse.cx, mouse.cy)
        draw("taschenmenue")
        ui.menu = nil
        point("neudat")
        draw("unbekannt")
        mouse, editor.inventory = nil, nil
        editor:cancel()
    end

    -- All signs in all colors.
    window.resize(1280, 800)
    window.begin()
    overlay.clear(0x1e3942)
    for i, sign in ipairs(Signs.list) do
        for j, color in ipairs(Signs.colors) do
            overlay.push(50 + (i - 1) * 84, 40 + (j - 1) * 64, 1.15)
            Signs.draw({sign = sign.id, color = color.id})
            overlay.pop()
        end
    end
    assert(window.screenshot("build/creations/zeichen.png"))
    window.finish()
    input, window.focused = original, focused
    print("PASS created articles in the admin tab, the inventory and the hand at three sizes")
end
