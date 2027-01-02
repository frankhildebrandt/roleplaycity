-- Who decided that a figure may die, who took that back, and who has died. An entry stays, also when the figure or its number
-- is gone. An older server ignores this table.
return [[
CREATE TABLE fates (
    id bigint PRIMARY KEY,
    figure text NOT NULL,
    person text NOT NULL,
    deed text NOT NULL,
    cause text NOT NULL,
    reason text NOT NULL,
    author text NOT NULL,
    account text NOT NULL,
    at timestamptz NOT NULL
);
CREATE INDEX fates_figure ON fates (figure)
]]
