-- The amounts that the project lead has set, and who changed them when. `reverts` is the number of a change that was taken
-- back, or 0. The wage of the three first jobs is for a server on which nobody has played yet. Any other keeps its own.
return [[
CREATE TABLE economy_rates (
    id text PRIMARY KEY,
    value bigint NOT NULL
);
CREATE TABLE economy_log (
    id bigint PRIMARY KEY,
    name text NOT NULL,
    account text NOT NULL,
    rate text NOT NULL,
    before bigint NOT NULL,
    after bigint NOT NULL,
    reverts bigint NOT NULL,
    at timestamptz NOT NULL
);
UPDATE job_ranks SET pay = 15000 WHERE job <= 3 AND pay = 0 AND NOT EXISTS (SELECT 1 FROM phones)
]]
