-- The hotlines of the jobs with their numbers and names.
local Lines = {}

-- Every job with a rank for it has a hotline. The jobs of one station share that of the station.
function Lines.list(jobs)
    local list, seen = {}, {}
    for _, job in ipairs(jobs and jobs:sorted() or {}) do
        for _, rank in ipairs(job.ranks) do
            local number = rank:desk()
            if rank:may("hotline") and not seen[number] then
                seen[number] = true
                list[#list + 1] = {number = number, name = job.name}
            end
        end
    end
    return list
end

function Lines.find(jobs, number)
    for _, entry in ipairs(Lines.list(jobs)) do if entry.number == number then return entry end end
end

return Lines
