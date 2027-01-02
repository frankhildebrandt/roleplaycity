-- The running client of "ben" with "ida" in front, as in tests/trade/desk.lua, with the menu and the hints of a robbery.
local Desk = require("tests.trade.desk")
local Scene = require("tests.robbery.scene")
local prompt = require("games.linden.police.prompt")
local Screen = setmetatable({}, {__index = Desk})
Screen.__index = Screen

function Screen.new()
    local self = setmetatable(Desk.new(), Screen)
    setmetatable(self.s, Scene)
    self.s.raids = self.s.sim.service.robbery
    self:stock({ziptie = 3, rope = 1}, {haze = 5, spark = 3})
    return self
end

function Screen:draw()
    local hud = self.client.hud
    if not self.inbox.paused then
        if hud.counter then hud.counter:draw() else prompt(self:view(), hud.fonts) end
    end
    hud:notice(self.inbox, nil, self.session.players[self.session.id])
end

function Screen:view() return self.client.style.view(self.client) end
function Screen:menu() return self.client.hud.counter end

-- Rows that can be chosen, or also the captions.
function Screen:rows(captions)
    local list = {}
    for _, row in ipairs(captions and self:menu().rows or self:menu().list) do list[#list + 1] = row.text end
    return table.concat(list, " | ")
end

-- Walk to the row with this text and confirm it. Returns the message that went out.
function Screen:pick(text)
    for _ = 1, 30 do
        local menu = self:menu()
        if menu.list[menu.at].text == text then
            self.s.ben.raidCredits = nil
            self:step({key = key.enter}, 0.1)
            return self:last()
        end
        self:step({key = key.down}, 0.02)
    end
    error("No row " .. text .. " in " .. self:rows())
end

-- What "ida" does to "ben".
function Screen:raid(message)
    self.s.ida.raidCredits = nil
    self:ida("raid " .. message)
    self:step(nil, 0.1)
end

return Screen
