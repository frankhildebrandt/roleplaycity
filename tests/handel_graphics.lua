-- check3d handel. The screen of a trade and of slipping somebody a thing. The pictures go to build/handel.
os.ensureDirectory("build/handel")
local Game = require("games.linden")
local Kit = require("tests.luggage")
local Record = require("games.linden.economy.record")
local test = require("tests.device_client")
local client, me, guest, sim = test.client, test.me, test.guest, test.sim
local session, editor = client.session, client.editor
local inbox, now, real = session.inbox, clock.now(), clock.now
clock.now = function() return now end
me.created, me.characterAge, me.characterName = true, 29, "Frank Nord"
guest.created, guest.characterAge, guest.characterName = true, 29, "Mira West"
session.world, session.managed, session.game = sim.world, true, Game
session.profile = Game.characters.parse(Game.characters.packet(me, "ready"))
editor:sync(session)
local mouse, button

local function step(options, name)
    now = now + 0.5
    local event = options or {}
    event.x, event.y = event.x or mouse and mouse.cx, event.y or mouse and mouse.cy
    test.step(event, name and "handel/" .. name or nil)
end

-- The pointer rests somewhere without a click.
local clicked = input.clicked
input.clicked = function(index) return index == button and clicked(0) end

local function click(area, index)
    button = index or 0
    step({x = area.cx, y = area.cy})
    button = nil
end

local function press(code) step({key = code}) end
local function layout() return editor.inventory:layout() end

local function field(id)
    for _, cell in ipairs(layout().group.cells) do if cell.id == id then return cell end end
end

local function stand(x, z)
    guest.x, guest.z = me.x + x, me.z + z
    sim.interest:update(guest)
end

local function stock(player, goods, pack)
    player.economy = Record.new()
    player.economy.pocket, player.economy.cash = Kit.fill("pocket", goods), 125050
    if pack then Kit.pack(player.economy, pack) end
    player.nextTrade, player.nextSlip = nil, nil
end

for _ = 1, 40 do step() end
me.yaw = 0
client.camera.yaw = 0
stand(0, -1.2)
guest.yaw = math.pi
stock(me, {haze = 5, apple = 2, water = 1, pistol = 1}, {beer = 2, bread = 1, tide = 6, salve = 3})
Kit.wear(me.economy, "hip", Kit.fill("holster", {knife = 1}))
Kit.wear(me.economy, "left", Kit.fill("suitcase", {bread = 2, apple = 1, water = 2, stew = 1}))
stock(guest, {spark = 4, water = 1, apple = 3}, {haze = 8, beer = 1, burger = 1, cola = 1})

for _, size in ipairs({{1280, 800}, {900, 640}, {560, 420}}) do
    window.resize(unpack(size))
    local function shot(name) return name .. "-" .. size[1] end
    me.nextTrade, guest.nextTrade, me.trade, guest.trade, inbox.trade, inbox.aidNote = nil, nil, nil, nil, nil, nil

    -- Asked on the street, in the wardrobe and with the bags open.
    test.remote("trade ask 1")
    step()
    step(nil, shot("anfrage"))
    press(string.byte("P"))
    step(nil, shot("anfrage-kleidung"))
    press(key.escape)
    press(key.tab)
    step()
    step(nil, shot("anfrage-taschen"))
    press(string.byte("N"))
    now = now + 5
    step()
    step()
    step(nil, shot("taschen"))

    -- The menus of a stack and the choice between two people.
    click(field("haze"), 1)
    step(nil, shot("menue"))
    local Menu = require("games.linden.economy.ui.menu")
    for i, choice in ipairs(editor.inventory.menu.choices) do
        if choice.name:find("Zustecken") then click(Menu.layout(editor.inventory.menu, layout()).rows[i]) break end
    end
    step(nil, shot("menge"))
    editor.inventory.partners = {{id = 2, name = "Vor dir · 1,2 m"}, {id = 3, name = "Ida Nord · Links von dir · 1,8 m"}}
    require("games.linden.trade.offer").ask(editor.inventory, editor.inventory.partners)
    client:render(1, "build/handel/" .. shot("personen") .. ".png")
    editor.inventory.menu = nil
    step()

    me.nextTrade, guest.nextTrade = nil, nil
    press(string.byte("H"))
    step(nil, shot("wartet"))
    press(key.escape)
    step(nil, shot("wartet-strasse"))
    test.remote("trade accept")
    step()
    step()
    step(nil, shot("leer"))

    -- Both lay things down, the last change stands out.
    click(field("haze"), 1)
    step(nil, shot("tisch-menue"))
    editor.inventory.menu = nil
    session:action("app trade put " .. Kit.at(me.economy.pocket, "haze") .. " 2")
    sim.tick = sim.tick + 60
    session:action("app trade put " .. Kit.at(me.economy.worn, "suitcase") .. " 0")
    session:action("app trade cash 1250")
    test.remote("trade put " .. Kit.at(guest.economy.pocket, "spark") .. " 3")
    test.remote("trade cash 30000")
    now = now + 5
    test.remote("trade put " .. Kit.at(guest.economy.worn, "pack") .. " 0")
    mouse = layout().theirs.rows[2]
    step(nil, shot("gefuellt"))
    step({chars = {("7,5"):byte(1, -1)}}, shot("bargeld"))
    press(key.escape)
    now = now + 5
    click(layout().confirm)
    step(nil, shot("bestaetigt"))
    session:action("app trade close")
    step()

    -- Twelve rows with long titles on both sides.
    inbox:receive("trade open 2")
    step()
    step()
    local rows = {"trade table 7 0 1 125050 99999999"}
    for i = 1, 12 do
        local good = ({"pack", "haze", "windstille", "suitcase", "pistol", "spirit"})[(i - 1) % 6 + 1]
        local title = good == "pack" and "Rucksack mit 8 × Hafennebel, Kaigold · Pils, Hopper Classic, 2 × Käsebrot, Apfel, Pistole und 30 × Patronen"
            or good == "suitcase" and "Koffer mit 2 × Käsebrot, Apfel, 2 × Mineralwasser und Kohleintopf"
            or "8 × " .. require("games.linden.economy.goods")[good].name
        rows[#rows + 1] = ("mine\t%s\t8\t%s\tpocket\t%d"):format(good, title, i)
        rows[#rows + 1] = ("theirs\t%s\t8\t%s"):format(good, title)
    end
    now = now + 5
    inbox:receive(table.concat(rows, "\n"))
    now = now + 5
    mouse = nil
    editor.inventory.container = Kit.worn(me.economy, "back").key
    step(nil, shot("voll"))
    mouse = layout().theirs.rows[7]
    step(nil, shot("inhalt"))
    inbox.trade = nil
    step()
    if editor.active then editor:finish() end
    inbox:receive("slip done 2 × Hafennebel")
    step(nil, shot("zugesteckt"))
end
clock.now = real
print("PASS handel")
