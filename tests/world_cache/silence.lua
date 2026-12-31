local Shelf = require("engine.client.shelf")
local drain = require("engine.client.drain")
-- A disk that never answers must not hold up the view, neither for one mesh nor for all of them.
local now, orders = 0, {}
local clockNow = clock.now
clock.now = function() return now end

local function request(_, name)
    local job = {name = name, answer = "waiting"}
    function job:state() return self.answer end
    function job:drop() self.answer = "absent" end
    function job:mesh() return {upload = function() end} end
    orders[#orders + 1] = job
    return job
end

local baked = {world = {request = request}, plan = {name = tostring}}

-- Work off a queue frame by frame. The disk answers unless the test says no. Returns the seconds and the built meshes.
local function run(shelf, count, answers)
    local queue, start, built = {}, now, 0
    for i = 1, count do queue[i] = i end
    while #queue > 0 do
        assert(now - start < 5, "The view never arrives")
        now = now + 1 / 60
        for _, job in ipairs(orders) do if job.answer == "waiting" and answers(job) then job.answer = "ready" end end
        drain(queue, shelf, nil, false, now + 1, function(item, hurry)
            local mesh = shelf:mesh(item, hurry)
            if not mesh then built = built + 1 end
            return mesh ~= "waiting"
        end)
    end
    return now - start, built
end

local function always() return true end
local function never() return false end
local shelf = Shelf.new(baked, function(item) return item, 0 end)
local seconds, built = run(shelf, 60, always)
assert(built == 0 and seconds < 0.2)

-- One lost answer costs a moment, and only this mesh comes from the generator.
seconds, built = run(shelf, 60, function(job) return job.name ~= "55" end)
assert(built >= 1 and built <= 60 and seconds < 0.4)

-- A silent disk gets no more orders, so nothing piles up behind it.
shelf = Shelf.new(baked, function(item) return item, 0 end)
orders = {}
seconds, built = run(shelf, 200, never)
assert(built == 200 and seconds < 0.4 and #orders <= Shelf.ahead)
local before = #orders
seconds, built = run(shelf, 200, never)
assert(built == 200 and seconds < 0.1 and #orders == before)

-- Once it has answered, the disk is welcome again.
seconds, built = run(shelf, 60, always)
assert(built <= 1 + Shelf.ahead and #orders > before)
clock.now = clockNow
