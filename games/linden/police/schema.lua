-- The sixth step of the database: exhibits, weapons and licences, everything the police leaves behind on the street, and
-- the rights to work with it. Every police rank gets the new rights together with the old one that fits. A rank keeps them
-- in a column of their own, so the previous server still understands the others.
return [[
ALTER TABLE job_ranks ADD COLUMN extra text NOT NULL DEFAULT '';
UPDATE job_ranks SET extra = concat_ws(',',
    CASE WHEN ',' || rights || ',' LIKE '%,apps,%' THEN 'arrest' END,
    CASE WHEN ',' || rights || ',' LIKE '%,ticket,%' THEN 'tow' END,
    CASE WHEN ',' || rights || ',' LIKE '%,edit,%' THEN 'licence' END)
    WHERE job IN (SELECT id FROM jobs WHERE base = 1);
CREATE TABLE exhibits (
    id bigint PRIMARY KEY,
    kind text NOT NULL,
    good text NOT NULL,
    amount integer NOT NULL,
    serial text NOT NULL,
    person integer,
    origin text NOT NULL,
    label text NOT NULL,
    officer text NOT NULL,
    at timestamptz NOT NULL,
    content text NOT NULL
);
CREATE TABLE firearms (
    serial text PRIMARY KEY,
    good text NOT NULL,
    owner integer REFERENCES phones ON DELETE CASCADE,
    state smallint NOT NULL,
    at timestamptz NOT NULL
);
CREATE INDEX firearms_owner ON firearms (owner);
CREATE TABLE licences (
    person integer NOT NULL REFERENCES phones ON DELETE CASCADE,
    kind text NOT NULL,
    valid boolean NOT NULL,
    officer text NOT NULL,
    at timestamptz NOT NULL,
    PRIMARY KEY (person, kind)
);
CREATE TABLE restraints (
    person integer PRIMARY KEY REFERENCES phones ON DELETE CASCADE,
    cuffs smallint NOT NULL,
    radius integer NOT NULL,
    x integer NOT NULL,
    z integer NOT NULL,
    place text NOT NULL,
    officer text NOT NULL,
    at timestamptz NOT NULL
);
CREATE TABLE traces (
    id bigint PRIMARY KEY,
    kind text NOT NULL,
    mark text NOT NULL,
    x double precision NOT NULL,
    z double precision NOT NULL,
    floor smallint NOT NULL,
    amount integer NOT NULL
);
CREATE TABLE barriers (
    id bigint PRIMARY KEY,
    kind smallint NOT NULL,
    x double precision NOT NULL,
    z double precision NOT NULL,
    yaw double precision NOT NULL
);
CREATE TABLE towed_cars (
    car integer PRIMARY KEY,
    kind smallint NOT NULL,
    code text NOT NULL,
    x double precision NOT NULL,
    z double precision NOT NULL,
    yaw double precision NOT NULL,
    yard text NOT NULL,
    officer text NOT NULL,
    role text NOT NULL,
    owner text NOT NULL,
    job integer NOT NULL,
    at timestamptz NOT NULL
);
CREATE TABLE door_states (
    door text PRIMARY KEY,
    locked boolean NOT NULL,
    broken boolean NOT NULL
)
]]
