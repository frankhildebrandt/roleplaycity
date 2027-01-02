-- How the ranks of the figures lie in the database: the first job in the table that every server knows, all others in a
-- table of their own. Moving between the two takes several statements. Their order never loses a job.
local Posts = {}

-- After a crash in between, or after a while with the previous server, a job can be in both tables or a figure without a
-- first one. The row of the first job counts, and without one another job moves up.
local repair = [[
INSERT INTO job_members (figure, rank) SELECT DISTINCT ON (figure) figure, rank FROM job_extras ORDER BY figure, job
    ON CONFLICT DO NOTHING;
DELETE FROM job_extras USING job_members, job_ranks WHERE job_members.figure = job_extras.figure
    AND job_ranks.id = job_members.rank AND job_ranks.job = job_extras.job
]]

-- Returns the first ranks, the extra ones by job, and the shifts with their job and desk.
function Posts.read(database, ranks)
    local list, extras, shifts = {}, {}, {}
    local function shift(figure, rank, desk)
        if tonumber(desk) > 0 then shifts[figure] = {job = rank.job.id, desk = tonumber(desk)} end
    end
    database:read(repair)
    for _, row in ipairs(database:read("SELECT figure, rank, shift_desk FROM job_extras")) do
        local figure, rank = row[1], ranks[tonumber(row[2])]
        extras[figure] = extras[figure] or {}
        extras[figure][rank.job.id] = rank
        shift(figure, rank, row[3])
    end
    for _, row in ipairs(database:read("SELECT figure, rank, shift_desk FROM job_members")) do
        list[row[1]] = ranks[tonumber(row[2])]
        shift(row[1], list[row[1]], row[3])
    end
    return list, extras, shifts
end

function Posts.first(jobs, figure, rank, desk)
    jobs:write([[INSERT INTO job_members (figure, rank, shift_desk) VALUES ($1, $2, $3)
        ON CONFLICT (figure) DO UPDATE SET rank = excluded.rank, shift_desk = excluded.shift_desk]], figure, rank.id, desk)
end

function Posts.extra(jobs, figure, rank, desk)
    jobs:write([[INSERT INTO job_extras (figure, job, rank, shift_desk) VALUES ($1, $2, $3, $4)
        ON CONFLICT (figure, job) DO UPDATE SET rank = excluded.rank, shift_desk = excluded.shift_desk]],
        figure, rank.job.id, rank.id, desk)
end

function Posts.cut(jobs, figure, job)
    jobs:write("DELETE FROM job_extras WHERE figure = $1 AND job = $2", figure, job.id)
end

function Posts.leave(jobs, figure)
    jobs:write("DELETE FROM job_members WHERE figure = $1", figure)
end

return Posts
