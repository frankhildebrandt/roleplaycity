-- Fits the clothes of one figure, at once or over several frames. Until then the figure keeps what it has on, and somebody
-- who has just arrived stays out of sight.
local Backstage = require("games.linden.character.backstage")
local Photos = require("games.linden.character.skin_photos")
local Wardrobe = require("games.linden.character.wardrobe")
local Fitting = {}
Fitting.__index = Fitting
-- All figures together may use this many seconds of a frame.
local budget = 0.002
local frame, spent = nil, 0

-- "pose" and "parts" hold the result. "look.cropJobs" are garments that the workshop may still be sewing.
-- A "hairy" fitting includes the body hair.
function Fitting.new(look, ink, hairy)
    return setmetatable({look = look, ink = ink, hairy = hairy, parts = {}, work = Fitting.sew}, Fitting)
end

-- Only let hair grow on finished clothes.
function Fitting.growth(look, pose, parts)
    return setmetatable({look = look, pose = pose, parts = parts, work = Fitting.grow}, Fitting)
end

function Fitting:sew()
    self.pose = Wardrobe.fit(self.look, self.ink, self.parts)
    if self.hairy then self:grow() end
end

function Fitting:grow()
    Wardrobe.grow(self.look, self.pose, self.parts)
end

-- Do everything now, even if a part of it is under way.
function Fitting:finish()
    self:drop()
    self.parts = {}
    self:sew()
end

-- Continue within the budget of the frame at "time" and return true as soon as the clothes are ready. An "urgent"
-- figure does not queue behind the others. Ask for outstanding work in every frame, even without any time left.
function Fitting:step(time, urgent)
    if frame ~= time then frame, spent = time, 0 end
    local now = clock.now()
    local from = now - spent
    if self.awaited and not Backstage.ready(self.awaited, from) then return false end
    if spent >= budget and not urgent then return false end
    self.run = self.run or coroutine.create(function() self:work() end)
    local done
    done, self.awaited = Backstage.resume(self.run, from, (urgent and now or from) + budget)
    spent = clock.now() - from
    return done
end

-- Give the photographs back when the figure needs something else in the meantime.
function Fitting:drop()
    Photos.release(self.parts)
end

return Fitting
