-- The seventeenth step of the database: who is tied by other civilians, what a robbery took from somebody so far, and how long
-- each figure has been online. Figures from before have usually been around long enough.
return [[
CREATE TABLE ties (
    person integer PRIMARY KEY REFERENCES phones ON DELETE CASCADE,
    kind smallint NOT NULL,
    loose timestamptz NOT NULL
);
CREATE TABLE robberies (
    person integer PRIMARY KEY REFERENCES phones ON DELETE CASCADE,
    cents integer NOT NULL,
    began timestamptz NOT NULL,
    calm timestamptz NOT NULL
);
CREATE TABLE online_time (
    person integer PRIMARY KEY REFERENCES phones ON DELETE CASCADE,
    seconds integer NOT NULL
);
INSERT INTO online_time (person, seconds)
    SELECT number, 18000 FROM phones WHERE created_at < now() - interval '7 days'
]]
