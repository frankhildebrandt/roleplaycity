-- The fourth step of the database: jobs with their ranks, people, doors and cars, and every change to that. Pay is in
-- cents. The three jobs of the start come along, with the rights and without the pay, as it was back then.
local Defaults = require("games.linden.jobs.defaults")
local Rights = require("games.linden.jobs.rights")
local jobs, ranks = {}, {}
for i, job in ipairs(Defaults()) do
    jobs[i] = ("(%d, '%s', %d)"):format(job.id, job.name, job.base)
    for place, rank in ipairs(job.ranks) do
        ranks[#ranks + 1] = ("(%d, %d, %d, '%s', %d, %d, '%s')"):format(rank.id, job.id, place, rank.title, 0,
            rank.grade, (Rights.columns(rank.rights)))
    end
end

return ([[
CREATE TABLE jobs (
    id integer PRIMARY KEY,
    name text NOT NULL,
    base smallint NOT NULL
);
CREATE TABLE job_ranks (
    id integer PRIMARY KEY,
    job integer NOT NULL REFERENCES jobs ON DELETE CASCADE,
    place integer NOT NULL,
    title text NOT NULL,
    pay integer NOT NULL CHECK (pay >= 0),
    grade smallint NOT NULL,
    rights text NOT NULL
);
CREATE INDEX job_ranks_job ON job_ranks (job);
CREATE TABLE job_members (
    figure text PRIMARY KEY,
    rank integer NOT NULL REFERENCES job_ranks ON DELETE CASCADE
);
CREATE INDEX job_members_rank ON job_members (rank);
CREATE TABLE job_doors (
    door text PRIMARY KEY,
    job integer NOT NULL REFERENCES jobs ON DELETE CASCADE,
    lowest integer NOT NULL,
    name text NOT NULL
);
CREATE TABLE job_cars (
    job integer NOT NULL REFERENCES jobs ON DELETE CASCADE,
    kind integer NOT NULL,
    lowest integer NOT NULL,
    PRIMARY KEY (job, kind)
);
CREATE TABLE job_bays (
    id integer PRIMARY KEY,
    job integer NOT NULL REFERENCES jobs ON DELETE CASCADE,
    x double precision NOT NULL,
    z double precision NOT NULL,
    yaw double precision NOT NULL,
    name text NOT NULL
);
CREATE TABLE job_log (
    id bigint PRIMARY KEY,
    name text NOT NULL,
    account text NOT NULL,
    job integer NOT NULL,
    place text NOT NULL,
    figure text NOT NULL,
    subject text NOT NULL,
    before text NOT NULL,
    after text NOT NULL,
    at timestamptz NOT NULL
);
INSERT INTO jobs VALUES %s;
INSERT INTO job_ranks VALUES %s
]]):format(table.concat(jobs, ", "), table.concat(ranks, ", "))
