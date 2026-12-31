local Client = require("engine.client")
local Devices = require("tests.devices")
local tableWalk = require("tests.table_walk")
local excursion = require("tests.excursion")
local phone = require("tests.phone_pair")
local Pair = {}
Pair.__index = Pair
local Look = require("games.linden.character.look")
local Templates = require("games.linden.editor.templates")
local Weather = require("games.linden.environment.weather")
local presets = {5, 6}
local edits = {
    {tip = 6, noseLength = 5, browTilt = 6, chest = 5, hair = 65, beard = 1, beardCut = 26, shoeCut = 14, shoeAccent = 11},
    {eyes = 5, spacing = 5, freckles = 3, liftL = 4, dress = 4, stockings = 19, stockingsCuff = 7,
        fullness = 8, thighSize = 6, armSize = 7, thighGap = 2, calfSize = 8},
}
local selected = {}
for slot, preset in ipairs(presets) do
    local draft = Look.decode(Templates.codes[preset])
    for field, value in pairs(edits[slot]) do draft[field] = value end
    if slot == 1 then
        draft.shoes = 4
    else
        -- Choosing a dress separates the original jacket and vest. Socks remain independent.
        draft.outfit, draft.jacket, draft.vest = 8, 3, 2
    end
    selected[slot] = Look.encode(draft)
end

local function edit(client, slot)
    client:action("editor")
    local editor = client.editor
    editor:set("template", presets[slot])
    editor:select(3)
    editor:focus(slot == 1 and 3 or 2)
    for field, value in pairs(edits[slot]) do editor:set(field, value) end
end

function Pair:stage(name)
    print(("Client %d | %s | %d Opus frames"):format(self.slot, name, self.stats.received))
    io.flush()
    self.state, self.since, self.startFrames = name, clock.now(), self.stats.received
    self.baseline = nil
    self.capture = "build/pair-" .. self.slot .. "-" .. name .. ".png"
end

-- Allow packets in flight to drain, then require a continuous interval of silence.
function Pair:silent(elapsed)
    if elapsed < 0.28 then return false end
    self.baseline = self.baseline or self.stats.received
    assert(self.stats.received == self.baseline, "Unexpected audio during " .. self.state)
    return elapsed > 0.83
end

function Pair:walk(me, other, elapsed, received)
    local session, state = self.client.session, self.state
    local x, z = 0, 0
    local doorOpen = session.open[self.cafe]
    if state == "editor" then
        if elapsed > 0.35 then
            assert(me.state.look ~= selected[self.slot], "An unsaved draft was replicated")
            assert(Look.encode(self.client.editor.draft) == selected[self.slot], "Unexpected layers in editor")
            self.client.editor:save()
            self:stage("appearance")
        end
    elseif state == "appearance" then
        if me.state.look == selected[self.slot] and other.state.look == selected[3 - self.slot] then
            -- On a LAN the appearance change also starts the eight-tick action cooldown.
            self.appearanceOK, self.greetAt = true, session.tick + 8
            self:stage("near")
        end
    elseif state == "near" then
        -- A slow first render may outlast the two-second greeting. Retry only until the peer replies.
        self.waved = self.waved or other.state.wave > 0
        local greet = self.slot == 2 and not self.waved
        local reply = self.slot == 1 and other.state.wave > 0
        if session.tick >= self.greetAt and (greet or reply) then
            session:action("wave")
            self.waveSent, self.greetAt = true, session.tick + 132
        end
        if self.slot == 2 and received >= 35 and self.waved then self:stage("leaving") end
        if self.slot == 1 and other.x > 14 then
            assert(self.waved, "Peer left before both gestures arrived")
            self:stage("distant")
        end
    elseif state == "leaving" then
        -- Follow the clear strip between the café seating and the second parked car.
        if math.abs(me.z - 4) > 0.1 then z = math.max(-1, math.min(1, (4 - me.z) * 2))
        elseif me.x < 15.6 then x = 1
        else self:stage("distant") end
    elseif state == "distant" then
        if self:silent(elapsed) and self.quietOK and (self.slot == 1 or elapsed > 1.25) then
            self.distanceOK = true
            self:stage("return")
        end
    elseif state == "return" then
        if self.slot == 2 then
            if me.x > 1.45 then x = -1 else self:stage("waiting") end
        elseif other.x <= 1.5 and received >= 10 then
            self:stage("approach")
        end
    elseif state == "approach" then
        -- Walk into the automatic sensor. A late manual toggle can close the door behind an older snapshot.
        if me.x < -0.2 then x = 1
        elseif doorOpen then self:stage("open")
        else z = -1 end
    elseif state == "waiting" and doorOpen then
        self:stage("open")
    elseif state == "open" then
        if self.slot == 1 then
            if me.z > -1.6 then z = -1
            elseif received >= 14 and elapsed > 1 then
                session:action("use")
                self:stage("closing")
            end
        elseif not doorOpen and other.z < -1 then
            self:stage("closed")
        end
    elseif state == "closing" and not doorOpen then
        self:stage("closed")
    elseif state == "closed" then
        -- The neighbour stays audible through the leaf, but only through the filter.
        local track = self.client.voice.listeners[other.id]
        self.doorOK = self.doorOK or received >= 10 and track and track.tone ~= nil
        if self.doorOK then
            if self.slot == 1 and elapsed > 1.35 then
                session:action("use")
                self:stage("opening")
            elseif self.slot == 2 and doorOpen then
                self:stage("resumed")
            end
        end
    elseif state == "opening" and doorOpen then
        self:stage("resumed")
    elseif state == "resumed" and received >= 15 then
        if self.slot == 1 then
            session:action("wave")
            self:stage("confirm")
        elseif other.state.wave > 0 then
            session:action("wave")
            self:stage("table")
        end
    elseif state == "confirm" and other.state.wave > 0 then
        self:stage("table")
    elseif state == "table" then
        x, z = tableWalk(self, me, other, session)
    elseif state == "seating" and elapsed >= 0.5 then
        self:stage("together")
    elseif state == "together" and received >= 20 then
        session:action("use")
        -- The other player can leave our interest area before the next poll.
        self.trip = true
        self:stage("standing")
    elseif self.social or state == "exchange" then
        self.social = true
        x, z = phone(self, me, other, elapsed, received)
    elseif self.trip then
        x, z = excursion(self, me, other, elapsed, received)
    end
    session:move(x, z, false)
end

function Pair:run()
    local session = self.client.session
    local started = clock.now()
    local last = started
    repeat
        local now = clock.now()
        -- A cold Metal runner can still be making progress after 90 seconds. Bound stalls and the whole run.
        if now - started >= 240 or (self.since and now - self.since >= 45) then
            error(("Pair timeout in %s after %.1f s (%.1f s total)"):format(
                self.state or "handshake", now - (self.since or started), now - started))
        end
        self.client:poll(math.min(0.1, now - last))
        last = now
        assert(not session.closed, session.status)
        if session.id then assert(self.slot == session.id, "Start slot 1 before slot 2") end
        local me, other = session.players[self.slot], session.players[3 - self.slot]
        if self.state == "complete" and now - self.since > 0.5 then break end
        if me and (other or self.trip) then
            if not self.state then
                edit(self.client, self.slot)
                self:stage("editor")
            end
            self:walk(me, other, now - self.since, self.stats.received - self.startFrames)
            self.client.voice:capture(self.appearanceOK, function(packet, sequence)
                session:voice(packet, sequence)
            end)
            if self.appearanceOK and other then
                assert(me.state.look == selected[self.slot] and other.state.look == selected[3 - self.slot])
            end
            session.host:flush()
        end
        -- The other process may still be compiling shaders. Keep servicing the socket without competing for the GPU.
        if self.state then self.client:render(now, self.capture) else clock.sleep(4) end
        if self.appearanceOK and other then
            local jaw = self.client.scene.avatars[other.id].motion.jaw
            self.mouthOK = self.mouthOK or (self.client.voice:level(other.id) > 0.01 and jaw > 0.04)
            if self.state == "distant" and now - self.since > 0.65 then
                assert(jaw < 0.02, "The mouth kept moving out of earshot")
                self.quietOK = true
            end
        end
        self.capture = nil
    until window.closing()
    self.client:close()
    assert(self.distanceOK and self.doorOK, "Missing distance or closed door check")
    assert(self.waveSent and self.waved, "Missing greeting or reply")
    assert(self.state == "complete", self.state)
    assert(self.appearanceOK and self.mouthOK and self.quietOK and self.onPass)
    assert(self.stats.captured > 100 and self.stats.received > 60 and self.stats.peak > 100)
    assert(self.stats.opens == 1 and self.stats.closes == 1)
    assert(self.direct and self.direct >= 35)
    assert(self.stats.spatial > 0 and self.stats.received - self.stats.spatial >= self.direct)
    print(("PASS pair %d | sent %d | decoded %d | 3D %d | phone %d | editor, voice, doors, seats, island, GLB, SMS, pin, call OK")
        :format(self.slot, self.stats.captured, self.stats.received, self.stats.spatial, self.direct))
end

-- Warm the editor and both outfits offline. Wet streets also need a separate reflection pass on the first frame.
local function warmup(client, players, slot)
    client.session = {players = players, id = slot, count = #players, inbox = client.game.inbox.new()}
    client.actors:update(players, 0)
    edit(client, slot)
    client:render(0)
    client.editor:cancel()
    client:render(0)
    client.world.environment = client.game.environment.preview(17, 0, Weather.types.rain)
    for id, player in ipairs(players) do player.state.look = selected[id] end
    client.actors:update(players, 0)
    client:render(0)
    assert(window.syncGPU(), "Could not finish loading the spawn scene")
    client.session, client.world.environment = nil, nil
end

return function(game, config)
    assert(config.slot == 1 or config.slot == 2, "Pair needs --slot 1 or --slot 2")
    config.hidden = true
    local devices = Devices.new(53 * config.slot)
    local client = Client.new(game, config, devices)
    -- Keep both hidden captures independent of the runner's desktop size.
    window.resize(960, 600)
    local players = {game.spawn(1, "Frank"), game.spawn(2, "Mira")}
    players[config.slot].name = config.name
    warmup(client, players, config.slot)
    client:connect()
    local cafe = client.world.grid:at(0, 0).shops[2].door
    setmetatable({client = client, slot = config.slot, stats = devices.stats, cafe = cafe.id}, Pair):run()
end
