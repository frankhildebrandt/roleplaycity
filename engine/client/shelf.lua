-- Meshes of one kind on their way from the baked world. Whoever needs one asks once per frame until it has arrived.
local Shelf = {ahead = 12}
Shelf.__index = Shelf
local places = 8

-- The game knows the block and the part for an item. Without a block it has to be built.
function Shelf.new(baked, address)
    return setmetatable({world = baked.world, name = baked.plan.name, address = address, jobs = {}, count = 0}, Shelf)
end

local function find(self, item)
    local block, part = self.address(item)
    return block and block * places + part, block, part
end

local function forget(self, key)
    self.jobs[key], self.count = nil, self.count - 1
end

-- Drop what no item of a new queue needs any more.
function Shelf:retain(queue)
    local wanted = {}
    for _, item in ipairs(queue) do wanted[find(self, item) or 0] = true end
    for key, job in pairs(self.jobs) do
        if not wanted[key] then
            job:drop()
            forget(self, key)
        end
    end
end

-- Ask early for the next items, so that the disk works while the game draws.
function Shelf:expect(queue, last, cache)
    for i = last, math.max(1, last - self.ahead + 1), -1 do
        if self.count >= self.ahead then return end
        local item = queue[i]
        local key, block, part = find(self, item)
        if key and not self.jobs[key] and not (cache and cache:has(item)) then
            self.jobs[key], self.count = self.world:request(self.name(block), block, part), self.count + 1
        end
    end
end

-- The finished job, or "waiting", or nothing if the game has to build this item itself.
function Shelf:take(item, patient)
    local key, block, part = find(self, item)
    if not key then return end
    local job = self.jobs[key]
    if not job then
        if not patient then return "waiting" end
        job = self.world:request(self.name(block), block, part)
        self.jobs[key], self.count = job, self.count + 1
    end
    if patient then self.world:wait(job) end
    local state = job:state()
    if state == "waiting" then return state end
    forget(self, key)
    return state == "ready" and job or nil
end

-- A finished mesh on the graphics card, or the same answers as above.
function Shelf:mesh(item, patient)
    local job = self:take(item, patient)
    if not job or job == "waiting" then return job end
    local mesh = job:mesh()
    mesh:upload()
    return mesh, job
end

return Shelf
