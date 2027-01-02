-- The three jobs a new server starts with. The ranks of a station number on from 5 * (base - 1), and each one may do
-- everything the ranks below it may.
local Ranks = require("games.linden.duty.ranks")
local Rights = require("games.linden.jobs.rights")

local grades = {"duty,doors,cars,hotline,apps,arrest", "ticket,release,tow", "notice,edit,calls,licence",
                "delete,void,private,log", "lead"}

-- What every rank earns for half an hour on duty, in cents.
local pay = 15000

local function build()
    local jobs = {}
    for base, name in ipairs({"Polizei", "Klinik", "Werkstatt"}) do
        local job, rights = {id = base, name = name, base = base, ranks = {}}, nil
        for grade, more in ipairs(grades) do
            rights = rights and rights .. "," .. more or more
            local id = 5 * (base - 1) + grade
            job.ranks[grade] = {id = id, title = Ranks[id], pay = pay, grade = grade, rights = Rights.read(rights, base)}
        end
        jobs[base] = job
    end
    return jobs
end

return build
