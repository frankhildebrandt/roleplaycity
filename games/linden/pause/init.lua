local Combat = require("games.linden.combat.control")
local Draw = require("games.linden.pause.draw")
local Film = require("games.linden.pause.film")
local Pages = require("games.linden.pause.pages")
local Panel = require("games.linden.ui.panel")
local Situation = require("games.linden.pause.situation")
local Spring = require("games.linden.pause.spring")
local ease = require("games.linden.ease")
local typed = require("games.linden.ui.typed")
-- The menu behind Escape. The world goes on meanwhile. Settings and map open on top of it, so leaving them leads back here.
local Pause = {}
Pause.__index = Pause
local sliding = 8

function Pause.new(fonts, dispatch)
    return setmetatable({fonts = fonts, dispatch = dispatch, film = Film.new(), slide = Spring.new()}, Pause)
end

local function turn(self, page)
    self.page, self.shown, self.row, self.note = page, page, 1, nil
end

function Pause:open(client)
    local me = client.session.players[client.session.id]
    self.situation, self.asked, self.haste = Situation.new(me), nil, nil
    Combat.lower(client.camera, self.dispatch)
    turn(self, "menu")
end

-- Ask before the game ends where no menu fits, such as during the registration or for somebody unconscious.
function Pause:ask()
    self.situation, self.asked = nil, true
    turn(self, "quit")
end

function Pause:close()
    self.page, self.situation, self.asked = nil, nil, nil
end

-- A journey from the map leads back into the game.
function Pause:heed(action)
    if action:match("^travel:") then self:close() end
end

-- Call once per frame, also while the menu is closed and the camera is still on its way.
function Pause:update(client, dt)
    local session = client.session
    local me = session.players[session.id]
    if session.closed or not me and not self.asked then self:close() end
    if self.situation and (session.inbox and session.inbox.paused or self.situation:urgent(me)) then
        self.haste = true
        self:close()
    end
    local portrait = self.situation ~= nil and Situation.calm(client.world, me)
    self.film:advance(client, portrait, not (client.settings and client.settings.active), self.haste, dt)
    self.slide:follow(self.page and 1 or 0, dt, sliding)
end

local acts = {}

function acts.resume(self) self:close() end

function acts.stay(self)
    if self.asked then return self:close() end
    turn(self, "menu")
    self.row = 4
end

function acts.leave(self) turn(self, "quit") end
function acts.quit(_, client) client.quit = true end
function acts.settings(self) self.dispatch("settings") end
function acts.map(self) self.dispatch("map") end

local function visit(self, page)
    local links = rawget(_G, "links")
    self.note = links and links.visit(page) or "failed"
end

local function choose(self, client, entry)
    if entry.link then return visit(self, entry[1]) end
    acts[entry[1]](self, client)
end

local function step(self, by)
    self.row = (self.row - 1 + by) % #Pages[self.page] + 1
end

local function point(self, client)
    local x, y = input.position()
    local moved = x ~= self.mx or y ~= self.my
    self.mx, self.my = x, y
    if not moved and not input.clicked(0) then return end
    for i, area in ipairs(Draw.layout(self.page, client).areas) do
        if Panel.hit(area, x, y) then
            self.row = i
            return input.clicked(0) and choose(self, client, Pages[self.page][i])
        end
    end
end

function Pause:control(client)
    if not window.focused() then return end
    local entries = Pages[self.page]
    if input.pressed(key.escape) then return acts[entries.back](self, client) end
    if input.pressed(key.enter) or input.pressed(key.space) then return choose(self, client, entries[self.row]) end
    if typed(key.up) or typed(key.left) then return step(self, -1) end
    if typed(key.down) or typed(key.right) then return step(self, 1) end
    point(self, client)
end

-- Whether the world is drawn through the camera of the menu.
function Pause:films()
    return self.film:away()
end

-- Whether the menu takes the place of the display. A map on top of it belongs to the display.
function Pause:covers(hud)
    return self.page ~= nil and not hud.device
end

function Pause:render(client)
    local front = client.settings and client.settings.active or self.page and client.hud and client.hud.device
    if front or self.slide.value == 0 or not self.shown then return end
    Draw.panel(self, client, ease(self.slide.value))
end

return Pause
