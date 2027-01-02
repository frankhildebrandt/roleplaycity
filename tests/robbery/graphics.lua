-- check3d ueberfall. Both sides of a robbery with every hint and every page of the menu, in a large, a small and the
-- smallest window. The pictures go to build/ueberfall.
os.ensureDirectory("build/ueberfall")
local Kit = require("tests.luggage")
local Record = require("games.linden.economy.record")
local Surrender = require("games.linden.robbery.surrender")
local test = require("tests.device_client")
local client, me, guest, sim = test.client, test.me, test.guest, test.sim
local hud, inbox = client.hud, client.session.inbox
local exchange = client.world.exchange
local now, real = clock.now(), clock.now
clock.now = function() return now end
local Z = {key = string.byte("Y")}
local size

local function step(options, name)
    now = now + 0.4
    test.step(options, name and ("ueberfall/%s-%d"):format(name, size) or nil)
end

-- The work of the server goes on for these seconds.
local function wait(seconds)
    for _ = 1, seconds * 10 do exchange.police:update() end
    now = now + seconds
end

local function choose(text, name)
    for _ = 1, 30 do
        local menu = hud.counter
        if menu.list[menu.at].text == text then
            me.raidCredits = nil
            step({key = key.enter})
            return step(nil, name)
        end
        step({key = key.down})
    end
    error("No row " .. text)
end

local function raise(player, up)
    player.state.emote, player.state.wave = up and Surrender.emote or nil, up and Surrender.held or 0
end

local function free(player)
    raise(player, false)
    player.state.cuffs, player.state.tie, player.state.ragdoll, player.state.sitting = nil, nil, nil, false
    player.economy.rest, player.raidCredits = 0, nil
end

local function raid(message)
    guest.raidCredits = nil
    test.remote("raid " .. message)
end

-- "me" robs "guest".
local function robber()
    step(nil, "ergeben-hinweis")
    step(Z)
    step(nil, "ergeben-menue")
    choose("Fesseln mit Kabelbinder", "fesseln-balken")
    wait(4.2)
    step(nil, "gefesselt-menue")
    choose("Durchsuchen", "durchsuchen-balken")
    wait(5.2)
    step(nil, "gefunden")
    choose("Bargeld  ·  812,50 EUR")
    wait(3.2)
    step(nil, "genommen")
    step({key = key.escape})
    step({key = key.escape})
    now = now + 7
    step(nil, "gefesselt-hinweis")
end

-- "guest" robs "me".
local function victim()
    raise(me, true)
    step(nil, "opfer-ergeben")
    step(Z)
    step(nil, "opfer-ergeben-menue")
    step(Z)
    raid("search 1")
    step(nil, "opfer-durchsucht")
    wait(5.2)
    raid("take 1 cash")
    wait(3.2)
    step(nil, "opfer-verlust")
    raid("tie 1 2")
    wait(4.2)
    now = now + 7
    step(nil, "opfer-gefesselt")
    step(Z)
    step(nil, "opfer-gefesselt-menue")
    step(Z)
    me.raidCredits = nil
    step({key = string.byte("F")})
    step(nil, "opfer-befreit-sich")
    step({key = string.byte("F")})
    exchange.police:stop(me)
    inbox.paused = now + 540
    me.state.ragdoll, me.economy.rest = true, 540
    raid("search 1")
    step(nil, "opfer-bewusstlos")
    step(Z)
    now = now + 7
    step(nil, "opfer-bewusstlos-stopp")
    step(Z)
    exchange.police:stop(guest)
    inbox.paused = nil
end

for _ = 1, 60 do step() end
me.created, guest.created, guest.characterAge = true, true, 29
client.camera.yaw = -me.yaw
guest.x, guest.z = me.x - 1.1 * math.sin(me.yaw) + 0.5, me.z - 1.1 * math.cos(me.yaw)
guest.yaw = me.yaw + math.pi
for _, window_ in ipairs({{1280, 800}, {900, 640}, {560, 420}}) do
    size = window_[1]
    window.resize(unpack(window_))
    client.scene.avatars = {}
    for _, player in ipairs({me, guest}) do
        free(player)
        player.economy = Record.new()
        player.economy.cash = 81250
        player.economy.pocket = Kit.fill("pocket", {ziptie = 4, rope = 1, apple = 2})
        Kit.wear(player.economy, "hip", Kit.fill("holster", {pistol = 1}))
        Kit.wear(player.economy, "left", Kit.fill("suitcase", {knife = 1, haze = 6}))
    end
    exchange.robbery.ledger.list, inbox.raided, inbox.police.note, inbox.alert = {}, nil, nil, nil
    inbox.police.bags = nil
    raise(guest, true)
    robber()
    free(guest)
    guest.state.ragdoll, guest.economy.rest = true, 600
    now = now + 7
    for _ = 1, 4 do step() end
    step(nil, "bewusstlos-hinweis")
    free(guest)
    victim()
end
clock.now = real
print("PASS ueberfall")
