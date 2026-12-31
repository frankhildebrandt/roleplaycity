-- One rank of a job. The ranks of a job stand in a list, the lowest first. `grade` picks one of the five uniforms of a
-- station, `rights` holds what the rank may do.
local Ranks = require("games.linden.duty.ranks")
local Rank = {}
Rank.__index = Rank

function Rank.new(job, fields)
    fields.job = job
    return setmetatable(fields, Rank)
end

function Rank:may(right)
    return self.rights[right] == true
end

function Rank:place()
    for i, rank in ipairs(self.job.ranks) do if rank == self then return i end end
end

-- Whether this rank is at least as high as another one of the same job. Without a rank every one is high enough.
function Rank:reaches(id)
    for _, rank in ipairs(self.job.ranks) do
        if rank == self then return rank.id == id or not id or id == 0 end
        if rank.id == id then return true end
    end
    return false
end

-- What the others see of the duty: a uniform, or the own clothes.
function Rank:dress()
    return Ranks.dress(self.job.base, self.grade)
end

-- Jobs of one station share its hotline, its radio channel and its files. All others have their own.
function Rank:desk()
    return self.job.base > 0 and self.job.base or self.job.id
end

return Rank
