local Cells = require("games.linden.environment.cells")
local Wind = require("games.linden.environment.wind")
-- The server draws the cells that cross the islands. A new one is born in every interval, and its numbers follow
-- from the seed, so no state has to be kept.
local Fronts = {}
Fronts.__index = Fronts

function Fronts.new(rule, seed)
    assert(rule.every > 0 and rule.life[1] >= 2 * Cells.fade and rule.speed[1] > 0 and rule.radius[1] > 0,
           "Invalid weather fronts")
    local draws, total = {}, 0
    for _, region in ipairs(rule.regions) do
        for kind, name in ipairs(Cells.kinds) do
            total = total + (region[name] or 0)
            draws[#draws + 1] = {region = region, kind = kind, below = total}
        end
    end
    assert((rule.life[2] + Cells.drying) / rule.every + 1 <= Cells.most, "Too many weather fronts at a time")
    return setmetatable({rule = rule, seed = (seed or 0) % 9973, draws = draws, total = total}, Fronts)
end

function Fronts:chance(index, salt)
    return (math.sin(index * 12.9898 + salt * 78.233 + self.seed * 0.6180) * 43758.5453) % 1
end

function Fronts:between(range, index, salt)
    return range[1] + (range[2] - range[1]) * self:chance(index, salt)
end

function Fronts:draw(index)
    local pick = self:chance(index, 1) * self.total
    for _, draw in ipairs(self.draws) do if pick < draw.below then return draw end end
end

local function round(value, step)
    return math.floor(value / step + 0.5) * step
end

-- Every cell drifts with the wind in the trees and waves and passes near the middle of its region halfway through its
-- life. Its numbers are rounded as they travel, so the server and the clients calculate with the same ones.
function Fronts:cell(index)
    local rule, draw = self.rule, self:draw(index)
    if not draw then return end
    local born, life = (index + self:chance(index, 2)) * rule.every, self:between(rule.life, index, 3)
    local speed, turn = self:between(rule.speed, index, 4), rule.turn * (2 * self:chance(index, 5) - 1)
    local c, s = speed * math.cos(turn), speed * math.sin(turn)
    local vx, vz = round(c * Wind.x - s * Wind.z, 0.01), round(s * Wind.x + c * Wind.z, 0.01)
    local x = draw.region.x + rule.stray * (2 * self:chance(index, 6) - 1)
    local z = draw.region.z + rule.stray * (2 * self:chance(index, 7) - 1)
    return {kind = draw.kind, born = round(born, 0.1), stop = round(born + life, 0.1),
            x = round(x - vx * life / 2, 1), z = round(z - vz * life / 2, 1), vx = vx, vz = vz,
            radius = round(self:between(rule.radius, index, 8), 1), power = self:between(rule.power, index, 9)}
end

-- All cells that rain or have left wet ground. The share weakens them while the whole world has the same weather.
-- In the cold a thunderstorm is a snowfall without lightning.
function Fronts:read(seconds, share, cold)
    local cells, rule = {}, self.rule
    if share <= 0 then return cells end
    local first = math.floor((seconds - rule.life[2] - Cells.drying) / rule.every)
    for index = first, math.floor(seconds / rule.every) do
        local cell = self:cell(index)
        if cell and cell.born < seconds and cell.stop + Cells.drying > seconds then
            cell.power = cell.power * share
            if cold and Cells.kinds[cell.kind] == "storm" then cell.kind = 1 end
            cells[#cells + 1] = cell
        end
    end
    return cells
end

return Fronts
