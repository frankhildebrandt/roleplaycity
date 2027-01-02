local Area = require("games.linden.gestures.area")
local Camera = require("engine.client.camera")
local Choreos = require("games.linden.gestures.choreos")
local Emotes = require("games.linden.character.animation.emotes")
local Inbox = require("games.linden.social.inbox")
local Layout = require("games.linden.gestures.area.layout")
local Palette = require("games.linden.gestures.layout")
local Store = require("games.linden.dancing.store")
local controls = require("games.linden.controls")

-- Play with the keys of one client on the floor of a server. "open" comes from tests/dancing.lua.
return function(open)
    local oldInput, oldWindow, oldStore = input, window, Store.current
    local down, sent = {}, {}
    input = setmetatable({
        down = function(code) return down[code] == true end, pressed = function(code) return down[code] == true end,
        repeated = function() return false end, clicked = function() return false end, position = function() return 0, 0 end,
        delta = function() return 0, 0 end, wheel = function() return 0 end, mouse = function() return false end,
        command = function() return false end,
    }, {__index = oldInput})
    window = setmetatable({focused = function() return true end, size = function() return 1240, 780 end}, {__index = oldWindow})
    Store.current = Store.open({name = "Tanz", hidden = true})

    local floor, me, other = open(77, {0, 0, 0}, {4, 0, 0}, {-3, 0, 0})
    local inbox, camera = Inbox.new(), Camera.new()
    camera.yaw = math.pi / 2
    local stage = inbox.dance
    local view = {me = me, players = floor.players, world = floor, inbox = inbox}
    local function press(...)
        down = {}
        for _, code in ipairs({...}) do down[type(code) == "string" and code:byte() or code] = true end
        local x, z = controls(camera, 1 / 60, function(action)
            sent[#sent + 1] = action
            if action:match("^dance") or action:match("^emote") or action == "cancel" then floor.act(1, action) end
        end, me, inbox, view)
        down = {}
        return x, z
    end
    local function wait(seconds)
        floor.step(seconds)
        if floor.mail[1] then inbox:receive(floor.mail[1]) end
        press()
    end
    local function expect(action) assert(table.remove(sent) == action, action) sent = {} end

    -- On foot the keys do what they always did.
    press("G")
    expect("wave")
    press("G", key.shift)
    expect("wave")
    assert(floor.act(1, "emote:20"))
    wait(0.2)
    assert(stage:open(me).style == Emotes[20].style)
    press("2")
    expect("emote:21")
    press("Q")
    local page = stage:open(me)
    assert(#sent == 0 and page.label == "Techno")
    press("1")
    expect("emote:" .. page[1].id)
    wait(6)
    assert(me.dance.id == page[1].id and stage:runs(page[1]) and not stage:runs(page[2]))
    -- Two quick steps lead two dances ahead.
    press("9")
    press("9")
    expect("emote:" .. page[3].id)
    press(key.space)
    expect("dance:accent:" .. page.style.accents[1])
    press(key.space, key.shift)
    expect("dance:accent:" .. page.style.accents[2])
    for _ = 1, 30 do press("Q") end
    assert(#sent == 0 and stage:open(me)[1])
    local x = press("D")
    assert(math.abs(x) < 1e-9 and #sent == 0)

    -- F turns to whoever stands in the middle of the view, a second time lets go.
    press("F")
    expect("dance:with:2")
    wait(0.1)
    assert(stage.partner == 2)
    press("F")
    expect("dance:apart")
    wait(0.1)
    assert(not stage.partner)
    camera.yaw = -math.pi / 2
    press("F")
    expect("dance:with:3")
    press("G")
    assert(#sent == 0 and stage:current() == "In der Nähe tanzt niemand.")
    assert(floor.act(2, "emote:13"))
    press("G")
    expect("dance:join:2")
    wait(0.1)
    assert(stage.leader == 2 and me.dance.id == other.dance.id)
    press("G")
    expect("dance:own")
    wait(0.1)
    assert(not stage.leader)

    -- Compose with the same keys, change it later and throw it away.
    press(key.enter)
    assert(stage.draft and #sent == 0)
    stage:turn(me, Emotes[20].style)
    press("1")
    press("1")
    press("3")
    press("2")
    press(key.backspace)
    press(key.enter)
    expect("dance:perform:20x2.22x1")
    assert(#Store.current == 1 and not stage.draft)
    wait(1)
    assert(stage.code == "20x2.22x1" and Store.current:label(stage.code) == "Eigene 1")
    press(key.enter)
    assert(stage.slot == 1 and #stage.draft == 2)
    press("1")
    press(key.enter)
    expect("dance:perform:20x2.22x1.20x1")
    assert(#Store.current == 1)
    wait(1)
    press(key.enter)
    for _ = 1, 4 do press(key.backspace) end
    press(key.enter)
    assert(#Store.current == 0 and #sent == 0)
    for i = 1, Store.most do Store.current:put(nil, {{id = 20, loops = i}}) end
    wait(20)
    assert(floor.act(1, "emote:13"))
    wait(5)
    press(key.enter)
    assert(not stage.draft and stage:current():find("belegt", 1, true))

    -- The page of the palette shows all of them, and refuses what the place does not offer.
    local menu = {me = me, players = floor.players}
    local area = Area.open(menu, Choreos)
    assert(#area.page.groups[2] == Store.most)
    for i, group in ipairs(area.page.groups) do
        assert(Layout.new(Palette.new(), area.page, i))
        for k, item in ipairs(group) do
            area.group = i
            assert(#item.label > 0 and #item.note > 0 and (area:refused(k) == nil))
        end
    end
    press("X")
    expect("cancel")
    wait(0.1)
    assert(not me.dance and not stage:follow(me))
    press("F")
    expect("take")
    menu.players = {me}
    area = Area.open(menu, Choreos)
    area.group = 3
    assert(area:refused(1) and area:refused(2))

    input, window, Store.current = oldInput, oldWindow, oldStore
end
