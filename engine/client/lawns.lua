local Lawns = {}
Lawns.__index = Lawns
local across, rowsPerFrame = 3, 4

-- Keep the ground of the tiles around the player for the grass on it. The game describes a tile row by row.
function Lawns.new(describe, baked)
    return setmetatable({describe = describe, shelf = baked and baked:shelf(baked.plan.lawn), ready = {}}, Lawns)
end

-- Somebody has changed the ground or what stands on it.
function Lawns:forget()
    self.ready, self.work = {}, nil
end

-- The nearest tile that has no grass yet and whether the camera stands on it.
local function missing(self, grid, player)
    local i, j = grid:index(player.x), grid:index(player.z)
    local best, nearest = math.huge
    for x = i - 1, i + 1 do
        for z = j - 1, j + 1 do
            local cell = grid:get(x, z)
            local slot = (z % across) * across + x % across
            if cell and self.ready[slot] ~= cell then
                local distance = (cell.x - player.x)^2 + (cell.z - player.z)^2
                if distance < best then best, nearest = distance, {cell = cell, slot = slot, urgent = x == i and z == j} end
            end
        end
    end
    return nearest
end

local function order(self, cell)
    self.shelf:retain({cell})
    self.shelf:expect({cell})
end

-- Order the grass for a new place before everything else, so that it has arrived when it is needed.
function Lawns:expect(grid, player)
    local work = self.shelf and not self.work and missing(self, grid, player)
    if work then order(self, work.cell) end
end

-- Grass from the disk arrives as a whole. False while it is on its way. Under the camera nobody waits for it.
local function begin(self, work)
    local job
    if self.shelf then
        order(self, work.cell)
        job = self.shelf:take(work.cell, work.urgent)
        if job == "waiting" then return false end
    end
    if job then
        work.lawn = {samples = job:numbers(), grow = function() return true end}
        if #work.lawn.samples == 0 then work.lawn = nil end
    else
        work.lawn = self.describe(work.cell)
    end
    return true
end

function Lawns:update(renderer, grid, player)
    local rows = 0
    while rows < rowsPerFrame or self.work and self.work.urgent do
        rows = rows + 1
        if not self.work then
            local work = missing(self, grid, player)
            if not work or not begin(self, work) then return end
            self.work = work
        end
        local work = self.work
        if not work.lawn or work.lawn:grow() then
            if work.lawn then renderer:lawn(work.cell.x, work.cell.z, work.lawn.samples) end
            self.ready[work.slot], self.work = work.cell, nil
        end
    end
end

return Lawns
