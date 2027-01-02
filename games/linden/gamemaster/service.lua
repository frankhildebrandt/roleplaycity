-- The tools of the game masters: announcements, weather and time of day, guest roles, hiding and prepared scenes. Only the
-- verified Discord role opens them. Every use is logged, and every change ends by itself or at a word.
local Announcements = require("games.linden.gamemaster.announcements")
local Ghost = require("games.linden.gamemaster.ghost")
local Guest = require("games.linden.gamemaster.guest")
local Journal = require("games.linden.gamemaster.journal")
local Orders = require("games.linden.gamemaster.orders")
local Permissions = require("engine.permissions")
local Scenes = require("games.linden.gamemaster.scenes")
local Sky = require("games.linden.gamemaster.sky")
local Wire = require("games.linden.records.wire")
local Service = {pause = 10}
Service.__index = Service

function Service.new(exchange, database)
    local sim, send = exchange.sim, exchange.send
    return setmetatable({
        exchange = exchange, sim = sim, send = send, sky = Sky.new(sim), announcements = Announcements.new(sim, send),
        scenes = Scenes.new(database), journal = Journal:new(database), watching = {},
    }, Service)
end

-- Game masters sign with the name of the own figure, also during a role.
local function author(player)
    local own = player.guest or player
    return own.characterName or own.name
end

local function allowed(player)
    return player.created and Permissions.allows(player, "directScene")
end

local function row(key, ticks, by, order)
    return Wire.row(key, math.max(0, math.ceil(ticks / 60)), by, Orders.write(order))
end

-- Whether somebody plays a guest or hides. Only that person can end it.
local function states(rows, player, other)
    if other.guest then rows[#rows + 1] = row(other == player and "role" or "-", 0, author(other), Guest.order(other)) end
    if other.hidden then rows[#rows + 1] = row(other == player and "hide" or "-", 0, author(other), {verb = "hide"}) end
end

-- Everything that is in effect right now. Whatever this person has to end comes before the many guests of others, as a
-- long list loses its end.
local function running(self, player)
    local rows, tick = {"direct running"}, self.sim.tick
    for _, entry in ipairs(self.announcements.list) do
        rows[#rows + 1] = row("notice " .. entry.id, entry.stop - tick, entry.by, entry.order)
    end
    for verb, entry in pairs(self.sky.active) do rows[#rows + 1] = row(verb, entry.stop - tick, entry.by, entry.order) end
    states(rows, player, player)
    for _, other in pairs(self.sim.players) do if other ~= player then states(rows, player, other) end end
    return table.concat(Wire.fit(rows), "\n")
end

local function log(self)
    return "direct log\n" .. table.concat(Wire.fit(self.journal:rows()), "\n")
end

local function broadcast(self, message)
    for _, player in pairs(self.sim.players) do
        if player.directing then self.send(player.id, type(message) == "string" and message or message(self, player)) end
    end
end

local function record(self, player, deed)
    self.journal:add({name = author(player), account = player.account, deed = deed})
end

local function note(self, player, deed)
    record(self, player, deed)
    broadcast(self, running)
    broadcast(self, log(self))
end

-- Tell the owner whether the tools are available. A role without the permission ends, as soon as there is room again.
local function sync(self, player)
    local open = allowed(player) or nil
    if player.hidden and not open then Ghost.finish(self.exchange, player) end
    if player.guest and not open then
        local own = Guest.finish(self.exchange, player)
        if not own then return end
        player = own
    end
    if player.directing == open then return end
    player.directing = open
    self.send(player.id, open and "direct on" or "direct off")
    if open then self.send(player.id, running(self, player)) end
end

local run = {}

function run.notice(self, player, order)
    return self.announcements:add(order, player, author(player))
end

function run.weather(self, player, order) self.sky:set(order, author(player)) end
run.clock = run.weather

-- From here on the guest answers for the connection.
function run.role(self, player, order)
    local guest, reason = Guest.begin(self.exchange, player, order)
    if not guest then return reason end
    sync(self, guest)
end

function run.hide(self, player)
    local reason = Ghost.begin(self.exchange, player)
    if reason then return reason end
    self.watching[player] = true
end

-- Returns the reason if the order is refused.
local function execute(self, player, order)
    if not order then return "invalid" end
    local reason = run[order.verb](self, player, order)
    if reason then return reason end
    local title, detail = Orders.describe(order)
    note(self, self.sim.players[player.id], title .. " · " .. detail)
    return "started"
end

-- Note what ended together with a figure or without a word from the game master. The others hear of it with the next update,
-- when the figure has left.
local function ended(self, player, deed)
    record(self, player, deed)
    self.stale = true
end

local function revealed(self, player)
    self.watching[player] = nil
    ended(self, player, "Beendet: Unsichtbar")
end

-- Requests by their first word. Each returns the status for the person who asked.
local verbs = {}

function verbs.view(self, player)
    self.send(player.id, running(self, player))
    self.send(player.id, log(self))
    self.send(player.id, "direct scenes")
    for _, scene in ipairs(self.scenes.list) do self.send(player.id, "direct scene " .. Scenes.describe(scene)) end
end

function verbs.run(self, player, line)
    return execute(self, player, Orders.read(line))
end

-- Ending something that has just ended by itself is no mistake.
function verbs.stop(self, player, key)
    if key == "role" then
        if not player.guest then return "gone" end
        local own, reason = Guest.finish(self.exchange, player)
        if not own then return reason end
        sync(self, own)
        return "ended"
    end
    if key == "hide" then
        if not player.hidden then return "gone" end
        Ghost.finish(self.exchange, player)
        revealed(self, player)
        return "ended"
    end
    local id, order = key:match("^notice (%d+)$"), nil
    if id then order = self.announcements:drop(tonumber(id)) else order = self.sky:drop(key) end
    if not order then return "gone" end
    note(self, player, "Beendet: " .. Orders.describe(order))
    return "ended"
end

local function share(self, scene)
    broadcast(self, "direct scene " .. Scenes.describe(scene))
end

function verbs.scene(self, player, name)
    local scene, reason = self.scenes:create(name)
    if not scene then return reason end
    share(self, scene)
    note(self, player, "Szene angelegt: " .. scene.name)
    return "created"
end

-- Everything else about a scene starts with its number. Another game master may have removed it meanwhile.
local function scenic(act)
    return function(self, player, data)
        local id, rest = data:match("^(%d+) ?(.*)$")
        local scene = id and self.scenes:find(tonumber(id))
        if not scene then return "gone" end
        return act(self, player, scene, rest)
    end
end

-- A step of a later version has no meaning here, but it can still be removed.
local function title(line)
    local order = Orders.read(line)
    return order and (Orders.describe(order)) or "Unbekannter Schritt"
end

verbs.keep = scenic(function(self, player, scene, line)
    local reason = self.scenes:add(scene, line)
    if reason then return reason end
    share(self, scene)
    note(self, player, ("Szene %s ergänzt: %s"):format(scene.name, title(line)))
    return "kept"
end)

-- A step goes by its place and its line, in case another game master has moved it meanwhile.
local function chosen(scene, data)
    local place, line = data:match("^(%d+) (.+)$")
    place = tonumber(place)
    if place and scene.steps[place] == line then return place, line end
end

verbs.cut = scenic(function(self, player, scene, data)
    local place, line = chosen(scene, data)
    if not place then return "gone" end
    self.scenes:cut(scene, place)
    share(self, scene)
    note(self, player, ("Szene %s gekürzt: %s"):format(scene.name, title(line)))
    return "removed"
end)

verbs.remove = scenic(function(self, player, scene)
    self.scenes:remove(scene.id)
    broadcast(self, "direct gone " .. scene.id)
    note(self, player, "Szene gelöscht: " .. scene.name)
    return "removed"
end)

verbs.play = scenic(function(self, player, scene, data)
    local _, line = chosen(scene, data)
    return line and execute(self, player, Orders.read(line)) or "gone"
end)

-- The roles of the connection are at most a quarter of a second old. Whoever has no right gets no answer at all.
function Service:receive(player, data)
    if not allowed(player) then return end
    local verb, detail = data:match("^(%l+) ?(.*)$")
    if not verbs[verb] then return end
    local status = "wait"
    if self.sim.tick >= (player.nextOrder or 0) then
        player.nextOrder = self.sim.tick + Service.pause
        status = verbs[verb](self, player, detail)
    end
    if status then self.send(player.id, "direct note " .. status) end
end

-- A guest leaves at the end of the role and with the connection.
function Service:leave(player)
    if self.watching[player] then revealed(self, player) end
    if not player.guest then return end
    Guest.unbind(self.exchange, player)
    ended(self, player, "Gastrolle beendet: " .. player.characterName)
end

-- The server ends, and with it every role and every hidden figure.
function Service:flush()
    for _, player in pairs(self.sim.players) do self:leave(player) end
end

function Service:update()
    for player in pairs(self.watching) do if not player.hidden then revealed(self, player) end end
    if self.stale then broadcast(self, log(self)) end
    local expired = self.announcements:update()
    if self.sky:update() or expired or self.stale then broadcast(self, running) end
    self.stale = nil
    for _, player in pairs(self.sim.players) do
        if player.guest then Guest.sustain(player) end
        sync(self, player)
    end
end

return Service
