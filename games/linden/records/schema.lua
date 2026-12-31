-- The files of the police and the clinic. A figure that starts over takes everything about it along.
return [[
ALTER TABLE phones ADD COLUMN name text NOT NULL DEFAULT '';
CREATE TABLE records (
    id bigint PRIMARY KEY,
    department smallint NOT NULL,
    kind text NOT NULL,
    form text NOT NULL,
    title text NOT NULL,
    body text NOT NULL,
    state smallint NOT NULL,
    private boolean NOT NULL,
    subject integer REFERENCES phones ON DELETE CASCADE,
    plate text NOT NULL,
    tags text NOT NULL,
    writer integer NOT NULL,
    author text NOT NULL,
    editor text NOT NULL,
    revision integer NOT NULL,
    created_at timestamptz NOT NULL,
    changed_at timestamptz NOT NULL
);
CREATE INDEX records_subject ON records (subject);
CREATE TABLE record_people (
    record bigint NOT NULL REFERENCES records ON DELETE CASCADE,
    person integer NOT NULL REFERENCES phones ON DELETE CASCADE,
    PRIMARY KEY (record, person)
);
CREATE INDEX record_people_person ON record_people (person);
CREATE TABLE record_links (
    record bigint NOT NULL REFERENCES records ON DELETE CASCADE,
    other bigint NOT NULL REFERENCES records ON DELETE CASCADE,
    PRIMARY KEY (record, other)
);
CREATE INDEX record_links_other ON record_links (other);
CREATE TABLE persons (
    department smallint NOT NULL,
    person integer NOT NULL REFERENCES phones ON DELETE CASCADE,
    marks text NOT NULL,
    notes text NOT NULL,
    PRIMARY KEY (department, person)
);
CREATE INDEX persons_person ON persons (person);
CREATE TABLE tickets (
    id bigint PRIMARY KEY,
    person integer NOT NULL REFERENCES phones ON DELETE CASCADE,
    offences text NOT NULL,
    cents integer NOT NULL,
    minutes integer NOT NULL,
    officer text NOT NULL,
    writer integer NOT NULL,
    issued_at timestamptz NOT NULL,
    paid boolean NOT NULL DEFAULT false,
    released boolean NOT NULL DEFAULT false
);
CREATE INDEX tickets_person ON tickets (person);
CREATE TABLE record_log (
    id bigint PRIMARY KEY,
    department smallint NOT NULL,
    name text NOT NULL,
    action text NOT NULL,
    subject text NOT NULL,
    at timestamptz NOT NULL
)
]]
