-- Who used the tools of the game masters, and the scenes they prepared. The steps of a scene are lines of orders.lua.
return [[
CREATE TABLE gamemaster_log (
    id bigint PRIMARY KEY,
    at timestamptz NOT NULL,
    account text NOT NULL,
    name text NOT NULL,
    deed text NOT NULL
);
CREATE TABLE gamemaster_scenes (
    id bigint PRIMARY KEY,
    name text NOT NULL,
    steps text NOT NULL
)
]]
