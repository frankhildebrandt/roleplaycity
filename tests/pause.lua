local Collector = require("tests.fuzz.collector")
local Crowd = require("tests.fuzz.crowd")
local Hurt = require("games.linden.influence.catalog").hurt
local Layouts = require("games.linden.gamepad.layouts")
local Photos = require("games.linden.photos")
local Pages = require("games.linden.pause.pages")
local Draw = require("games.linden.pause.draw")
local Film = require("games.linden.pause.film")
local Pose = require("games.linden.pause.pose")
local Screen = require("tests.fuzz.screen")
local Wounds = require("games.linden.combat.wounds")
local native = assert(rawget(_G, "links"), "The client lacks its links")
local crowd = Crowd.new(Collector.new(3))
local screen = Screen.new(crowd)
local client, me = screen.client, crowd.players[1]
local session, pause, hud, camera = client.session, client.pause, client.hud, client.camera
local pi, asked = math.pi, {}
client.photos = Photos.new(client.fonts)
client.scene.fov = function() return 62 end
client.scene.graphics, client.scene.style = {}, client.style
session.action = function(_, action)
    asked[#asked + 1] = action
    crowd:ask(1, action)
end

-- A body without clothes or bones besides the two that the camera asks for.
local body = {scale = 1, offset = 0, eyeY = 1.6, pose = {}}
function body.pose.pivot(_, bone) return bone end
function body.pose.point(_, bone) return 0, bone == "head" and (body.flat and 0.5 or 1.6) or (body.flat and 0.5 or 0.95), body.flat and bone == "head" and -0.7 or 0 end

local function distance(a, b) return math.sqrt((a.x - b.x)^2 + (a.y - b.y)^2 + (a.z - b.z)^2) end

-- One frame with this input. Returns the view the world is drawn through.
local function frame(event, dt)
    screen.event, session.profile = event or {}, crowd.profiles[1]
    client.editor:sync(session)
    client:control(dt or 1 / 60)
    screen.event = {}
    body.x, body.z, body.yaw, body.ground = me.x, me.z, me.yaw, client.world:height(me.x, me.z)
    camera:place(client.world, me)
    return pause:films() and pause.film:view(client) or camera
end

local function press(code) return frame({key = type(code) == "string" and code:byte() or code}) end
local function wait(count) for _ = 1, count do frame() end end

local function stand(x, z, yaw)
    me.x, me.z, me.yaw, me.speed = x, z, yaw or 0, 0
    client.scene.avatars[1] = {motion = body}
    camera.yaw, camera.pitch, camera.first = -me.yaw, 0.1, false
    wait(30)
end

local function rested(message)
    wait(120)
    assert(not pause.page and not pause:films() and not client.quit, message)
end

-- Escape opens the menu, looks the figure in the face and returns to exactly the view from before.
local function journey(first)
    stand(-108, 60, 0.7)
    camera.first = first
    wait(30)
    local yaw, pitch, zoom = camera.yaw, camera.pitch, camera.zoom
    local before = frame()
    before = {x = before.eye.x, y = before.eye.y, z = before.eye.z}
    press(key.escape)
    assert(pause.page == "menu" and not client.quit, "Escape opens the menu")
    wait(120)
    local portrait = frame()
    assert(portrait ~= camera and distance(portrait.eye, {x = me.x, y = body.ground + 1.3, z = me.z}) < 3)
    local ahead = (me.x - portrait.eye.x) * math.sin(me.yaw) + (me.z - portrait.eye.z) * math.cos(me.yaw)
    assert(ahead > 1.5, "The camera stands in front of the face")
    press(key.escape)
    assert(not pause.page and pause:films(), "The second one drives back")
    rested()
    assert(camera.yaw == yaw and camera.pitch == pitch and camera.zoom == zoom and camera.first == first)
    assert(distance(before, frame().eye) < 1e-6, "The view from before")
end
journey(false)
journey(true)

-- Nothing jumps, also when the key comes again on the way, and every frame rate arrives in about a second.
for _, turn in ipairs({6, 18, 33, 500}) do
    stand(-108, 60, 0.7)
    press(key.escape)
    local last, lastYaw, steps, arrived = frame(), nil, {}, nil
    last, lastYaw = last.eye, last.yaw
    for i = 1, 200 do
        local view = (i == turn or i == turn + 9) and press(key.escape) or frame()
        steps[i] = distance(view.eye, last)
        local turned = math.abs(Pose.turn(lastYaw, view.yaw))
        local push = math.abs(steps[i] - (steps[i - 1] or 0))
        assert(steps[i] < 0.4 and push < 0.12 and turned < 0.22, ("A jump of %.2f m and %.2f rad"):format(steps[i], turned))
        last, lastYaw = view.eye, view.yaw
        arrived = arrived or pause.film.travel.value > 0.97 and i
    end
    assert(turn < 500 or arrived > 48 and arrived < 75, arrived)
    press(key.escape)
    if pause.page then press(key.escape) end
    rested()
end
for _, rate in ipairs({20, 240}) do
    local film = Film.new()
    for _ = 1, rate * 0.5 do film.travel:follow(1, 1 / rate, 5.6) end
    assert(math.abs(film.travel.value - 0.769) < 0.002, film.travel.value)
end

-- Somebody who prefers less motion gets a cut.
stand(-108, 60)
client.scene.graphics.calm = true
press(key.escape)
wait(1)
assert(pause.film.travel.value == 1)
press(key.escape)
wait(1)
assert(not pause:films())
client.scene.graphics.calm = nil
rested()

-- The eye keeps clear of every wall on the whole way, in a narrow flat and with the back to the wall.
local checked = 0
for _, spot in ipairs({{1148.62, 12795.89}, {1149.3, 12795.0}, {1145.27, 12795.89}, {1145.27, 12798.54}, {1149.02, 12800.24}}) do
    for turn = 0, 7 do
        stand(spot[1], spot[2], turn * pi / 4)
        press(key.escape)
        for _ = 1, 90 do
            local view = frame()
            if view ~= camera then
                local point = {x = me.x, y = body.ground + 1.23, z = me.z}
                assert(client.world:trace(point, view.eye, 0.02) == 1, "A wall between the camera and the figure")
                checked = checked + 1
            end
        end
        press(key.escape)
        rested()
    end
end
assert(checked > 2000, "Hardly any portrait in the flat")

-- The key that closes one menu never opens the pause menu. It only opens from the game itself.
stand(-108, 60)
local function opened()
    return hud.device or hud.admin or client.settings.active or client.gestures.active or client.editor.active
        or client.photos.mode
end
local menus = {
    settings = function() client:action("settings") end, gestures = function() client:action("gestures") end,
    sheet = function() client:action("sheet") end, pockets = function() client:action("pockets") end,
    editor = function() client:action("editor") end, photo = function() client:action("photo") end,
    elevator = function() client:action("elevator") end,
}
for _, app in ipairs({"phone", "tablet", "map", "help"}) do menus[app] = function() client:action(app) end end
for app in pairs(require("games.linden.devices.apps").screens) do
    menus["app " .. app] = function()
        client:action("tablet")
        hud:show(app, client.style.view(client))
    end
end
local count = 0
for name, open in pairs(menus) do
    client.photos.camera = nil
    wait(2)
    local ok = pcall(open)
    if ok and opened() then
        count = count + 1
        local presses = 0
        while opened() do
            press(key.escape)
            presses = presses + 1
            assert(not pause.page and not client.quit and presses < 6, name .. " shares its Escape with the pause menu")
        end
        press(key.escape)
        assert(pause.page == "menu", "No pause menu after " .. name)
        press(key.escape)
        assert(not pause.page)
    else
        hud:dismiss(true)
    end
end
assert(count >= 30, count .. " menus")

-- Settings and map open on top of the menu and lead back to it. The darkness makes room for the picture.
press(key.escape)
press(key.down)
press(key.enter)
assert(client.settings.active and pause.page)
wait(120)
assert(pause.film.mood.value < 0.05 and pause.film.travel.value == 1)
press(key.escape)
assert(not client.settings.active and pause.page == "menu" and pause.row == 2)
press("O")
assert(not client.settings.active, "The keys of the game rest")
press(key.down)
press(key.enter)
assert(hud.device and pause.page and not pause:covers(hud))
press(key.escape)
assert(not hud.device and pause.page == "menu" and pause:covers(hud))
client:action("map")
client:action("travel:cafe")
assert(not pause.page, "A journey leads back into the game")
hud:dismiss(true)
rested()

-- Only the button ends the game, and it asks first.
press(key.escape)
press(key.up)
press(key.up)
press(key.up)
press(key.enter)
assert(pause.page == "quit" and pause.row == 1 and not client.quit)
press(key.escape)
assert(pause.page == "menu" and pause.row == 4 and not client.quit)
press(key.enter)
press(key.enter)
assert(pause.page == "menu" and not client.quit, "The careful answer is the first one")
local function click(row)
    local area = Draw.layout(pause.page, client).areas[row]
    frame({x = area.cx, y = area.cy})
end
click(4)
click(2)
assert(client.quit)
client.quit = nil
press(key.escape)
press(key.escape)
rested()

-- Every choice lies inside the window, apart from the others, also in a small one.
for _, size in ipairs({{1280, 800}, {560, 420}, {480, 360}, {2560, 1080}}) do
    screen.width, screen.height = size[1], size[2]
    for _, page in ipairs({"menu", "quit"}) do
        local layout = Draw.layout(page, client)
        for i, area in ipairs(layout.areas) do
            assert(area.x >= layout.stage and area.x + area.w <= size[1] and area.y > layout.top)
            assert(area.y + area.h < layout.hint - 6, size[1] .. " " .. page)
            for j = 1, i - 1 do
                local other = layout.areas[j]
                assert(area.y >= other.y + other.h or area.x >= other.x + other.w)
            end
        end
        assert(#layout.areas == #Pages[page] and layout.note < layout.hint - 6)
    end
end
screen.width, screen.height = 1280, 800

-- Movement, weapon and pedals rest while the menu is open.
stand(-108, 60)
local moved
local move = session.move
session.move = function(_, x, z, run) moved = {x, z, run} end
screen.walking = ("W"):byte()
frame()
assert(moved[2] ~= 0)
camera.aim = {}
press(key.escape)
assert(moved[1] == 0 and moved[2] == 0 and not moved[3] and not camera.aim and asked[#asked] == "app arm lower")
wait(5)
assert(moved[1] == 0 and moved[2] == 0)
screen.walking = nil
press(key.escape)
rested()
session.move = move

-- A blow, a fall, cuffs or somebody who leads the figure away end the menu. What was there before does not.
local state = me.state
local alarms = {
    flinch = function() state.activity = Wounds.flinch end, fall = function() state.ragdoll = true end,
    hurt = function() state.influence = Hurt.index end, cuffs = function() state.cuffs = 1 end,
    car = function() state.car = 1 end, led = function() me.x = me.x + 3 end,
    unconscious = function() session.inbox.paused = {} end,
}
for name, happen in pairs(alarms) do
    stand(-108, 60)
    press(key.escape)
    wait(60)
    assert(pause.page)
    happen()
    frame()
    assert(not pause.page, name .. " needs the player")
    wait(40)
    assert(not pause:films(), name .. " needs the view at once")
    state.activity, state.ragdoll, state.influence, state.cuffs, state.car, session.inbox.paused = nil, nil, nil, nil, nil, nil
end
state.cuffs = 1
stand(-108, 60)
press(key.escape)
wait(30)
assert(pause.page == "menu", "Somebody in cuffs may pause")
press(key.escape)
state.cuffs = nil
rested()

-- In a moving car the road stays in sight, standing it makes room for the portrait.
local car = client.world.vehicles.list[1]
local place = {x = car.x, z = car.z, speed = car.speed}
state.car, state.sitting, car.speed = car.id, true, 9
stand(car.x, car.z, car.yaw)
press(key.escape)
wait(30)
assert(pause.page and not pause:films())
car.speed = 0
wait(90)
assert(pause:films())
press(key.escape)
rested()
car.speed, state.car, state.sitting = place.speed, nil, nil

-- Somebody lying is seen from above.
stand(-108, 60)
state.bed, body.flat = 1, true
press(key.escape)
wait(120)
assert(frame().eye.y > body.ground + 1.5)
press(key.escape)
state.bed, body.flat = nil, nil
rested()

-- Where no menu fits, such as for somebody unconscious or during the registration, Escape asks before the game ends.
session.inbox.paused = {}
press(key.escape)
assert(pause.page == "quit" and pause.asked and not client.quit)
press(key.escape)
assert(not pause.page and not client.quit)
press(key.escape)
press(key.down)
press(key.enter)
assert(client.quit)
client.quit, session.inbox.paused = nil, nil
pause:close()
client.editor.active, client.editor.leave = true, true
local control, sync = client.editor.control, client.editor.sync
client.editor.control, client.editor.sync = function() end, function() end
frame()
assert(pause.asked and not client.quit)
press(key.escape)
assert(not pause.page and client.editor.active and not client.quit)
client.editor.control, client.editor.sync, client.editor.active = control, sync, false
rested()

-- Without a figure there is nothing to lose: while connecting and after a lost connection Escape ends the game.
session.players = {}
press(key.escape)
assert(client.quit)
session.players, client.quit, session.closed = crowd.players, nil, "Verbindung verloren"
press(key.escape)
assert(client.quit)
client.quit, session.closed = nil, nil

-- Start opens and closes the menu. B closes it and never opens it, and nobody leaves an unconscious body by pressing B.
for _, name in ipairs({"foot", "stop", "armed", "aim", "wheel", "asked foot", "asked armed"}) do
    assert(Layouts[name].start == key.escape)
    for button, code in pairs(Layouts[name]) do assert(button == "start" or code ~= key.escape, name .. " " .. button) end
end
for _, name in ipairs({"foot", "stop", "dance", "bound", "armed", "aim"}) do
    assert(Layouts["asked " .. name].dpright == ("N"):byte() and Layouts["asked " .. name].rightshoulder == ("J"):byte())
end
assert(Layouts.menu.b == key.escape and Layouts.menu.start == key.escape and Layouts.menu.a == key.enter)
assert(Layouts.asleep.start == key.escape and not Layouts.asleep.b and not Layouts.asleep.back)

-- The client knows two fixed pages, the same the gateway links to. A test never reaches the browser or the clipboard, so
-- look at the lock before anything is visited.
assert(native.live == false, "A test must not open pages")
assert(native.visit("discord") == "held" and native.visit("issues") == "held")
local file = assert(io.open("cmd/gateway/web/layout.html"))
assert(file:read("*a"):find('href="' .. native.address("discord") .. '"', 1, true), "The gateway knows another Discord")
file:close()
assert(native.address("issues") == "https://github.com/frankhildebrandt/roleplaycity/issues")
assert(not native.address("https://example.org") and not native.visit("https://example.org"))
local visited = {}
rawset(_G, "links", {visit = function(name) visited[#visited + 1] = name return "opened" end})
stand(-108, 60)
press(key.escape)
click(5)
click(6)
assert(visited[1] == "discord" and visited[2] == "issues" and pause.note == "opened" and pause.page == "menu")
rawset(_G, "links", nil)
click(5)
assert(pause.note == "failed")
rawset(_G, "links", native)
press(key.escape)
rested()
