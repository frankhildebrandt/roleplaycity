-- The third step of the database: what the workshop built into a car and who changed what.
return [[
CREATE TABLE car_fits (
    car smallint PRIMARY KEY,
    kind smallint NOT NULL,
    code text NOT NULL
);
CREATE TABLE car_log (
    id bigint PRIMARY KEY,
    name text NOT NULL,
    account text NOT NULL,
    role text NOT NULL,
    car smallint NOT NULL,
    kind smallint NOT NULL,
    driver text,
    action text NOT NULL,
    before text NOT NULL,
    after text NOT NULL,
    at timestamptz NOT NULL
)
]]
