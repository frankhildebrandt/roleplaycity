local Game = require("games.linden")
local Style = require("games.linden.client")
local Inbox = require("games.linden.partners.inbox")
local Menu = require("games.linden.partners.menu")
local Prompt = require("games.linden.partners.prompt")
local Templates = require("games.linden.editor.templates")
local Catalog = require("games.linden.partners.catalog")

-- The real avatar and scene passes, with a fixed camera, no network session and no audio input.
window.open(960, 720, "Zu zweit", true)
window.limit(0)
assert(not window.visible() and os.ensureDirectory("build/partners"))
local fonts = require("engine.client.fonts").new()
local world = require("engine.world").new(Game.layout)
local scene = require("engine.client.scene").new(world, Style, fonts)
local a, b = Game.spawn(1, "Nora"), Game.spawn(2, "Karim")
local actors, inbox = {a, b}, Inbox.new()
local camera = {eye = {x = 0.3, y = 1.33, z = 7.18}, target = {x = 0, y = 1.02, z = 5}, yaw = 0}
a.state.look, b.state.look = Templates.codes[2], Templates.codes[3]
a.x, b.x, a.z, b.z = -0.55, 0.55, 5, 5
a.yaw, b.yaw = -math.pi/2, math.pi/2
a.distance, b.distance, a.level, b.level = 0, 0, 0, 0

local function capture(name, action, tick, draw)
    for id, actor in ipairs(actors) do
        actor.tick = tick
        actor.state.partner = action and {action = action, start = 0, lead = id == 1, peer = 3-id,
            passed = not Catalog.labels[action] and tick >= Catalog.contact}
    end
    local time = 1 + tick/60
    scene:update(a, actors, time)
    local held = scene.avatars[1].held or scene.avatars[2].held
    if action and not Catalog.labels[action] then
        assert(held and held.action == action and not (scene.avatars[1].held and scene.avatars[2].held))
    else
        assert(not held)
    end
    scene:render(a, actors, camera, time)
    if draw then draw() end
    assert(not window.visible() and window.screenshot("build/partners/" .. name .. ".png"))
    window.finish()
end

capture("shake", "shake", 83)
capture("hug", "hug", 98)
capture("dance", "dance", 140)
capture("give", "water", 45)
capture("take", "water", 124)
for _, prop in ipairs({"water", "apple", "bread", "pastry", "stew", "coffee", "beer", "spirit", "parcel"}) do
    capture(prop, prop, Catalog.contact)
end
if arg[3] == "details" then
    local Look = require("games.linden.character.look")
    local Figure = require("games.linden.character.figure")
    local function outfit(actor, template, height, size)
        local look = Look.decode(Templates.codes[template])
        look.height = height
        for _, name in ipairs(Figure.fields) do look[name] = size end
        actor.state.look = Look.encode(look)
    end
    camera.eye, camera.target = {x = 0.62, y = 1.6, z = 5.94}, {x = 0, y = 1.32, z = 5}
    capture("close-shake", "shake", 89)
    capture("close-water", "water", 87)
    for _, size in ipairs({1, 5, 9}) do
        outfit(a, 2, 1, size)
        outfit(b, 3, 9, size)
        camera.eye, camera.target = {x = -1.05, y = 1.6, z = 6.62}, {x = 0, y = 1.11, z = 5}
        capture("dance-" .. size, "dance", 101)
        capture("hug-" .. size, "hug", 111)
        camera.eye, camera.target = {x = 0.21, y = 2.85, z = 5.65}, {x = 0, y = 1.14, z = 5}
        capture("above-" .. size, "hug", 111)
    end
    outfit(a, 2, 5, 5)
    outfit(b, 8, 5, 5)
    camera.eye, camera.target = {x = -0.81, y = 1.4, z = 6.36}, {x = 0, y = 1.17, z = 5}
    capture("hug-equal", "hug", 115)
    camera.eye, camera.target = {x = 0.3, y = 1.33, z = 7.18}, {x = 0, y = 1.02, z = 5}
end
window.resize(560, 420)
window.begin()
window.finish()
local session = {id = 1, tick = 720, players = actors, replication = {world = world}, inbox = {partners = inbox, order = {}}}
local menu = Style.gestures.new(fonts, function() error("Unexpected action while drawing") end)
menu:open(a, session)
capture("gestures", nil, 720, function() menu:render() end)
capture("menu", nil, 720, function() Menu.open(menu) menu:render() end)
menu:close()
local editor = Style.editor.new({hidden = true, name = a.name}, fonts)
editor.profile = {name = "Nora West", code = a.state.look}
editor:open(a, true)
local ui = require("games.linden.economy.ui").new(editor)
ui.state, ui.at, ui.request, ui.inbox, ui.session = a.economy, clock.now(), nil, session.inbox, session
ui:open("bag", "pocket")
ui:open("item", "water")
capture("item", nil, 720, function() ui:draw() end)
ui.rows[2].action()
capture("recipient", nil, 720, function() ui:draw() end)
inbox:receive("invite 1 water Nora West")
capture("invite", nil, 721, function() Prompt.draw(menu, inbox) end)
print("PASS Partnergesten, sichtbare Gegenstände und Zustimmung im verdeckten Fenster")
