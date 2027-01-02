local Dice = {}
Dice.__index = Dice
local modulus,factor = 2147483647,48271

-- The same seed rolls the same row of numbers on every machine. The first rounds only part neighbouring seeds.
function Dice.new(seed)
    local self = setmetatable({state=seed%(modulus-1)+1},Dice)
    for _=1,3 do self:roll(1) end
    return self
end

-- A whole number from one up to the count.
function Dice:roll(count)
    self.state = self.state*factor%modulus
    return math.floor(self.state/modulus*count)+1
end

function Dice:pick(list) return list[self:roll(#list)] end

function Dice:chance(percent) return self:roll(100)<=percent end

-- A number between both ends in a hundred steps.
function Dice:between(low,high) return low+(high-low)*(self:roll(101)-1)/100 end

return Dice
