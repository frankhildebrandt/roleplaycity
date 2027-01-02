-- A figure can belong to further jobs beside its first one, which stays in `job_members`. The previous server only knows
-- that one and ignores the new table.
return [[
CREATE TABLE job_extras (
    figure text NOT NULL,
    job integer NOT NULL REFERENCES jobs ON DELETE CASCADE,
    rank integer NOT NULL REFERENCES job_ranks ON DELETE CASCADE,
    shift_desk integer NOT NULL DEFAULT 0,
    PRIMARY KEY (figure, job)
);
CREATE INDEX job_extras_job ON job_extras (job);
CREATE INDEX job_extras_rank ON job_extras (rank)
]]
