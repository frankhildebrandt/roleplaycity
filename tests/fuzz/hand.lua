local pick = require("tests.fuzz.requests").pick
-- Random keys, clicks and words. Keys that open something come first as long as nothing is open.
local Hand = {}
Hand.__index = Hand
local random = math.random

local openers = {"I", "T", "O", "H", "E", "K", "J", "P", "M", "N", key.tab, key.f1, key.f2, key.f3, key.f4, key.f5, key.f6}
local directions = {false, ("W"):byte(), ("W"):byte(), ("S"):byte(), ("A"):byte(), ("D"):byte()}
local codes = {}
for i, code in ipairs(openers) do openers[i] = type(code) == "string" and code:byte() or code end
for name, code in pairs(key) do
    if type(code) == "number" and name ~= "escape" then codes[#codes + 1] = code end
end
for code = string.byte("0"), string.byte("Z") do codes[#codes + 1] = code end
table.sort(codes)

function Hand.new(screen) return setmetatable({screen = screen}, Hand) end

local moves = {}

-- Onto a button of the phone or the tablet, or anywhere on other screens.
function moves:click()
    local frame = self.screen.client.hud.frame
    local areas = frame and frame.areas
    if not areas or #areas == 0 then
        return "click", {x = random(self.screen.width), y = random(self.screen.height), button = random(8) == 1 and 1 or 0}
    end
    local box = pick(areas)
    return "click " .. box.id, {x = frame.x + frame.scale * (box.x + box.w / 2), y = frame.y + frame.scale * (box.y + box.h / 2)}
end

function moves:press()
    local code = random(6) == 1 and key.escape or not self.screen:open() and random(3) > 1 and pick(openers) or pick(codes)
    return "key " .. code, {key = code, hold = random(4) == 1 and key.shift or nil}
end

function moves:write()
    local text = {}
    for i = 1, random(6) do text[i] = random(5) == 1 and random(160, 0x2500) or random(32, 126) end
    return "text " .. table.concat(text, " "), {text = text}
end

function moves:wheel()
    return "wheel", {x = random(self.screen.width), y = random(self.screen.height), wheel = random(-3, 3)}
end

-- Open the phone by the notice that has just come up.
function moves:notice()
    local box = self.screen.client.hud.peekBox
    return "click on a notice", {x = box.x + box.w / 2, y = box.y + 20}
end

local often = {"click", "click", "click", "press", "press", "write", "wheel"}

-- Returns what the hand does and the input for the screen. Meanwhile the other hand walks or drives.
function Hand:move()
    if random(20) == 1 then self.screen.walking = pick(directions) end
    if self.screen:open() then return moves[pick(often)](self) end
    return moves[self.screen.client.hud.peekBox and random(3) == 1 and "notice" or "press"](self)
end

return Hand
