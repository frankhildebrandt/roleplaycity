local Characters = require("games.linden.character.service")
local Closet = require("games.linden.closet")
local Economy = require("games.linden.economy.service")
local venue = require("games.linden.character.venues")

-- The closet, shops and tailor of a registered character, answered in memory without a game account.
local Wardrobe = {}
Wardrobe.__index = Wardrobe

-- Whatever the free character editor put on counts as owned, so no till charges for it.
local function hang(player)
    local closet = player.closet or {}
    for _, piece in ipairs(Closet.from(player.state.look)) do
        if not Closet.owns(closet, piece.content) then closet = Closet.with(closet, piece) end
    end
    player.closet = closet
end

local function profile(player, status)
    return {status = status, code = player.state.look, created = true, name = player.name, age = 30}
end

-- Only Ironhook has a till and a map to reach the shops. Elsewhere the free editor stays in charge.
function Wardrobe.available(ui, sheet)
    return ui.admin ~= nil and not ui.me.state.duty and (sheet or venue(ui.me) ~= nil)
end

function Wardrobe.open(ui, sheet)
    assert(ui.sim.soloLab and not ui.sim.profiles)
    local me, inbox = ui.me, ui.session.inbox
    hang(me)
    inbox.closet, me.closetSent = me.closet, #me.closet
    local self = setmetatable({
        ui = ui, managed = true, id = me.id, players = ui.sim.players, inbox = inbox, profile = profile(me, "ready"),
        exchange = {sim = ui.sim, send = function(_, message) inbox:receive(message) end},
    }, Wardrobe)
    ui.editor.profile = self.profile
    ui.editor:open(me, sheet)
    return self
end

-- The editor reaches the same services that answer on the server.
function Wardrobe:action(data)
    local me, order = self.ui.me, data:match("^app econ (.+)$")
    if order then return Economy.receive(self.exchange, me, order) end
    self.profile = profile(me, Characters.request(self.ui.sim, me, data))
end

function Wardrobe:sync()
    self.ui.editor:sync(self)
end

-- Without a profile the editor is the free character editor again.
function Wardrobe:close()
    self.ui.editor.profile = nil
end

return Wardrobe
