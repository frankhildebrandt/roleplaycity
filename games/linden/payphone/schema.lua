-- Who called whom from a public telephone. Only the project lead reads it.
return [[
CREATE TABLE payphone_calls (
    id bigint PRIMARY KEY,
    place text NOT NULL,
    name text NOT NULL,
    account text NOT NULL,
    number text NOT NULL,
    dialled text NOT NULL,
    reached text NOT NULL,
    seconds integer NOT NULL,
    at timestamptz NOT NULL
)
]]
