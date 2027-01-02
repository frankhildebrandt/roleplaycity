-- Dancing beside everything else that wants the same keys or hands: meals, the menu behind Escape and the photo mode.
local Client = require("engine.client")
local Consume = require("games.linden.consume")
local Dance = require("games.linden.gestures.dance")
local Dancing = require("games.linden.dancing")
local Fixture = require("tests.economy.fixture")
local Game = require("games.linden")
local Inbox = require("games.linden.social.inbox")
local Kit = require("tests.luggage")
local Situation = require("games.linden.pause.situation")
local controls = require("games.linden.controls")

-- A drink goes on while somebody dances. The key for cancelling ends one after the other.
local function meals()
    local f = Fixture.new()
    local p = f:join(1, "Nora")
    local function act(action) return Game.action(f.sim.world, p, f.sim.players, action) end
    local function wait(seconds)
        for _ = 1, seconds * 20 do
            Consume.step(f.sim.service, p, 1 / 20)
            Dancing.tick(p, 1 / 20, nil, nil, f.sim.players)
        end
    end
    p.economy.pocket = Kit.fill("pocket", {water = 2})
    p.economy.thirst = 3000
    f:action(p, "use " .. Kit.at(p.economy.pocket, "water"), "started")
    assert(act("emote:20"))
    wait(3)
    assert(p.meal and p.dance and p.state.consumeAge >= 2, "The dance took the glass away")
    local back = Game.state.decode(Game.state.encode(p.state))
    assert(back.consume == "water" and back.emote == 20)
    assert(act("cancel") and not p.meal and p.dance, "The first cancel ends the meal")
    assert(act("cancel") and not p.dance and not Dance.current(p.state), "The second one ends the dance")
    act("emote:20")
    f:action(p, "use " .. Kit.at(p.economy.pocket, "water"), "started")
    wait(30)
    assert(not p.meal and not p.state.consume and Kit.count(p.economy.pocket, "water") == 1)
end

-- Somebody who dances up to a partner keeps the menu open. Being led away on foot closes it, and so does a fall.
local function situation()
    local me = {x = 0, z = 0, state = {emote = 20, wave = 1}}
    local open = Situation.new(me)
    me.x = 4
    assert(not open:urgent(me), "The way to a partner closed the menu")
    me.state.ragdoll = true
    assert(open:urgent(me))
    me.state = {}
    assert(Situation.new({x = 0, z = 0, state = {}}):urgent(me))
end

-- The keys of the dance only count in the open game. Behind the menu and in the finder they mean something else.
local function keys()
    local oldInput, oldWindow = input, window
    local down, sent, opened = nil, {}, 0
    input = setmetatable({
        down = function() return false end, pressed = function(code) return code == down end, clicked = function() return false end,
        repeated = function() return false end, position = function() return 0, 0 end, delta = function() return 0, 0 end,
        wheel = function() return 0 end, mouse = function() return false end, command = function() return false end,
    }, {__index = oldInput})
    window = setmetatable({focused = function() return true end}, {__index = oldWindow})
    local me = {id = 1, x = 0, z = 0, yaw = 0, speed = 0, state = {emote = 20, wave = 1}}
    local session = {id = 1, players = {me}, inbox = Inbox.new(), profile = {created = true}, move = function() end, host = {flush = function() end}}
    local view = {me = me, players = session.players, world = {}, inbox = session.inbox}
    local pause = {update = function() end, control = function() end, open = function() opened = opened + 1 end}
    local client = setmetatable({
        session = session, pause = pause, world = view.world, camera = require("engine.client.camera").new(),
        style = {controls = controls, view = function() return view end}, hud = {control = function() return false, false end},
        dispatch = function(action) sent[#sent + 1] = action end, transmit = function() end,
    }, Client)
    local function press(code)
        down, sent = code, {}
        client:control(1 / 60)
        return #sent
    end
    local moves = {string.byte("1"), string.byte("9"), string.byte("F"), string.byte("G"), key.space, key.enter}
    assert(press(moves[1]) == 1 and sent[1] == "emote:20", "The dance mode does not listen")
    assert(press(key.escape) == 0 and opened == 1 and me.state.wave == 1, "Escape opens the menu and the dance goes on")
    pause.page = "menu"
    for _, code in ipairs(moves) do assert(press(code) == 0, "The dance listens behind the menu") end
    pause.page = nil
    client.photos = {mode = "finder", update = function() end, control = function() return true end}
    for _, code in ipairs(moves) do assert(press(code) == 0, "The dance listens in the finder") end
    client.photos = nil
    assert(press(moves[1]) == 1)
    input, window = oldInput, oldWindow
end

meals()
situation()
keys()
