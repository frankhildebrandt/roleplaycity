-- The articles that the project leadership has created, and what happened to them. `id` is the number that stands in the
-- saved profiles. A row stays for good, so no number comes back with another meaning. An older server ignores both
-- tables, but it cannot read a profile that holds such an article. The limits are those of creations/fields.lua: a thing
-- without a size would lie on top of others, and a line that is too long would never reach a client.
return [[
CREATE TABLE created_goods (
    id integer PRIMARY KEY CHECK (id BETWEEN 2048 AND 4095),
    code text NOT NULL UNIQUE,
    name text NOT NULL CHECK (char_length(name) BETWEEN 1 AND 24),
    text text NOT NULL CHECK (char_length(text) <= 80),
    grams integer NOT NULL CHECK (grams BETWEEN 1 AND 30000),
    w smallint NOT NULL CHECK (w BETWEEN 1 AND 8),
    h smallint NOT NULL CHECK (h BETWEEN 1 AND 6),
    stack boolean NOT NULL,
    sign text NOT NULL CHECK (char_length(sign) <= 24),
    color text NOT NULL CHECK (char_length(color) <= 24),
    state text NOT NULL CHECK (char_length(state) <= 24),
    note text NOT NULL CHECK (char_length(note) <= 200),
    retired boolean NOT NULL,
    issued integer NOT NULL,
    revision integer NOT NULL,
    author text NOT NULL,
    account text NOT NULL,
    at timestamptz NOT NULL
);
CREATE TABLE created_goods_log (
    id bigint PRIMARY KEY,
    good integer NOT NULL,
    deed text NOT NULL,
    amount integer NOT NULL,
    detail text NOT NULL,
    author text NOT NULL,
    account text NOT NULL,
    at timestamptz NOT NULL
);
CREATE INDEX created_goods_log_good ON created_goods_log (good)
]]
