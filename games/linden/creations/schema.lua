-- The articles that the project leadership has created, and what happened to them. `id` is the number that stands in the
-- saved profiles. A row stays for good, so no number comes back with another meaning. An older server ignores both
-- tables, but it cannot read a profile that holds such an article.
return [[
CREATE TABLE created_goods (
    id integer PRIMARY KEY CHECK (id BETWEEN 2048 AND 4095),
    code text NOT NULL UNIQUE,
    name text NOT NULL,
    text text NOT NULL,
    grams integer NOT NULL,
    w smallint NOT NULL,
    h smallint NOT NULL,
    stack boolean NOT NULL,
    sign text NOT NULL,
    color text NOT NULL,
    state text NOT NULL,
    note text NOT NULL,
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
