-- The seventh step of the database: the cars people bought, with their state and the garage they come back to, and who
-- else has a key. `arrives` is the Unix time at which an ordered car reaches that garage, otherwise 0.
-- `impound` names the reason if the police had the car towed, and `locked` tells that it keeps the car.
-- The log of the workshop names the plate from now on, since a private car gets a new number each time.
return [[
CREATE TABLE cars (
    plate text PRIMARY KEY,
    owner text NOT NULL,
    kind smallint NOT NULL,
    code text NOT NULL,
    condition text NOT NULL,
    doors integer NOT NULL,
    garage text NOT NULL,
    arrives bigint NOT NULL DEFAULT 0,
    impound text NOT NULL DEFAULT '',
    locked boolean NOT NULL DEFAULT false,
    bought_at timestamptz NOT NULL DEFAULT now()
);
CREATE INDEX cars_owner ON cars (owner);
CREATE TABLE car_keys (
    plate text NOT NULL REFERENCES cars ON DELETE CASCADE ON UPDATE CASCADE,
    figure text NOT NULL,
    PRIMARY KEY (plate, figure)
);
ALTER TABLE car_log ADD COLUMN plate text NOT NULL DEFAULT ''
]]
