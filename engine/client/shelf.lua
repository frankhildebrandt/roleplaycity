-- Meshes of one kind on their way from the baked world. Whoever needs one asks once per frame until it has arrived.
local Shelf = {ahead = 12}
Shelf.__index = Shelf
local places, patience = 8, 0.25

-- The game knows the block and the part for an item. Without a block it has to be built.
function Shelf.new(baked, address)
    return setmetatable({world = baked.world, name = baked.plan.name, address = address, jobs = {}, since = {}, count = 0}, Shelf)
end

local function find(self, item)
    local block, part = self.address(item)
    return block and block * places + part, block, part
end

local function forget(self, key)
    self.jobs[key], self.count = nil, self.count - 1
end

-- Nobody needs this order any more. A slow disk still owes its overdue answer.
local function drop(self, key)
    local job = self.jobs[key]
    if job ~= self.overdue then job:drop() end
    forget(self, key)
end

-- An item that has its mesh, from wherever, must not keep a place among the orders.
function Shelf:cancel(item)
    local key = find(self, item)
    if key and self.jobs[key] then drop(self, key) end
end

-- Drop what no item of a new queue needs any more.
function Shelf:retain(queue)
    local wanted = {}
    for _, item in ipairs(queue) do wanted[find(self, item) or 0] = true end
    for key in pairs(self.jobs) do
        if not wanted[key] then drop(self, key) end
    end
end

-- Order the nearest items that nobody has ordered yet, so that the disk works while the game draws.
function Shelf:expect(queue, cache)
    for i = #queue, 1, -1 do
        if self.count >= self.ahead or self.overdue then return end
        local item = queue[i]
        local key, block, part = find(self, item)
        if key and not self.jobs[key] and not (cache and cache:has(item)) then
            self.jobs[key], self.count = self.world:request(self.name(block), block, part), self.count + 1
            self.since[key] = clock.now()
        end
    end
end

-- A disk that owes an answer for too long gets no more orders until it has given this one.
local function silent(self, key, job)
    if self.overdue and self.overdue:state() ~= "waiting" then self.overdue = nil end
    if not self.overdue and job and clock.now() - self.since[key] > patience then self.overdue = job end
    return self.overdue ~= nil
end

-- The finished job, or "waiting", or nothing if the game has to build this item itself. Never wait for the disk here:
-- whoever needs the item now goes without a job that has no answer yet, and so does everybody while the disk is silent.
function Shelf:take(item, now)
    local key = find(self, item)
    if not key then return end
    local job = self.jobs[key]
    local state = job and job:state() or "waiting"
    if state == "waiting" and not now and not silent(self, key, job) then return state end
    if state == "ready" then
        forget(self, key)
        return job
    end
    if job then drop(self, key) end
end

-- A finished mesh on the graphics card, or the same answers as above.
function Shelf:mesh(item, now)
    local job = self:take(item, now)
    if not job or job == "waiting" then return job end
    local mesh = job:mesh()
    mesh:upload()
    return mesh, job
end

return Shelf
