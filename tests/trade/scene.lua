-- "ben" and "ida" face to face with a table between them.
local Kit = require("tests.luggage")
local Wire = require("games.linden.records.wire")
local Scene = setmetatable({}, {__index = require("tests.handover.scene")})
Scene.__index = Scene

function Scene.new(store, database)
    return setmetatable(require("tests.handover.scene").new(store, database), Scene)
end

function Scene:trade(player, message)
    self.f.sent = {}
    self.sim.service:receive(player, "trade " .. message)
end

-- The last message of this kind, without the prefix and the kind, or nothing.
function Scene:heard(player, kind)
    for i = #self.f.sent, 1, -1 do
        local id, text = unpack(self.f.sent[i])
        local rest = id == player.id and text:match("^trade " .. kind .. " ?(.*)$")
        if rest then return rest end
    end
end

function Scene:open()
    self.ben.nextTrade, self.ben.trade, self.ida.trade = nil, nil, nil
    self:run(0.5)
    self:trade(self.ben, "ask " .. self.ida.id)
    assert(self:heard(self.ben, "sent") == self.ida.id .. " 20", self:heard(self.ben, "refused"))
    self:trade(self.ida, "accept")
    assert(self:heard(self.ben, "open") == tostring(self.ida.id) and self:heard(self.ida, "open") == tostring(self.ben.id))
end

-- Lay the first thing of this kind on the table.
function Scene:put(player, bag, id, count)
    if type(bag) ~= "table" then return getmetatable(Scene).__index.put(self, player, bag, id, count) end
    self:run(0.2)
    self:trade(player, ("put %s %d"):format(Kit.at(bag, id), count or 0))
    return self:heard(player, "refused")
end

function Scene:pay(player, cents)
    self:run(0.2)
    self:trade(player, "cash " .. cents)
    return self:heard(player, "refused")
end

-- What somebody sees: number, confirmations, cash and the rows of both sides.
function Scene:table(player)
    local lines = Wire.split(assert(self:heard(player, "table")), "\n")
    local stamp, mine, theirs, cash, credit = lines[1]:match("^(%d+) ([01]) ([01]) (%d+) (%d+)$")
    table.remove(lines, 1)
    return {stamp = stamp, mine = mine == "1", theirs = theirs == "1", cash = tonumber(cash), credit = tonumber(credit), rows = lines}
end

function Scene:confirm(player)
    self:trade(player, "confirm " .. self.ben.trade.stamp)
    return self:heard(player, "refused")
end

return Scene
