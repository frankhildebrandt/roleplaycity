-- Fits the clothes of one figure, at once or over several frames while the figure keeps wearing what it has on.
local Photos = require("games.linden.character.skin_photos")
local Wardrobe = require("games.linden.character.wardrobe")
local Fitting = {}
Fitting.__index = Fitting
-- All figures together may use this many seconds of a frame.
local budget = 0.002
local frame, spent = nil, 0

-- "pose" and "parts" hold the result. "look.cropJobs" are garments that the workshop may still be sewing.
function Fitting.new(look, ink)
    return setmetatable({look = look, ink = ink}, Fitting)
end

local function work(self)
    for _, job in pairs(self.look.cropJobs or {}) do
        while not job:ready() do coroutine.yield() end
    end
    self.pose, self.parts = Wardrobe.fit(self.look, self.ink, function(parts, waiting)
        self.parts = parts
        if waiting or clock.now() >= self.deadline then coroutine.yield() end
    end)
end

function Fitting:finish()
    self.pose, self.parts = Wardrobe.fit(self.look, self.ink)
end

-- Continue within the budget of the frame at "time" and return true as soon as the clothes are ready. An "urgent"
-- figure does not queue behind the others.
function Fitting:step(time, urgent)
    if frame ~= time then frame, spent = time, 0 end
    if spent >= budget and not urgent then return false end
    self.run = self.run or coroutine.create(work)
    local start = clock.now()
    self.deadline = start + (urgent and budget or budget - spent)
    local success, reason = coroutine.resume(self.run, self)
    spent = spent + clock.now() - start
    if not success then error(debug.traceback(self.run, reason), 0) end
    return coroutine.status(self.run) == "dead"
end

-- Give the photographs back when the figure needs something else in the meantime.
function Fitting:drop()
    Photos.release(self.parts)
end

return Fitting
