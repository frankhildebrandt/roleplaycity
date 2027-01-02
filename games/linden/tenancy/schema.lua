-- The tenth step of the database: who rents which flat of the city and who else has a key. A figure rents one flat at a
-- time. `ends` is the Unix time at which the contract runs out. A contract that ran out stays until its tenant has heard
-- of it, so the same flat may already stand in a younger row.
return [[
CREATE TABLE homes (
    tenant text PRIMARY KEY,
    unit text NOT NULL,
    ends bigint NOT NULL,
    locked boolean NOT NULL DEFAULT true,
    signed_at timestamptz NOT NULL DEFAULT now()
);
CREATE TABLE home_keys (
    tenant text NOT NULL REFERENCES homes ON DELETE CASCADE ON UPDATE CASCADE,
    figure text NOT NULL,
    PRIMARY KEY (tenant, figure)
)
]]
