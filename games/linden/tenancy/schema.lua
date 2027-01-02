-- The tenth step of the database: who rents which flat, garage or container of the city and who else has a key. A figure
-- may rent several. `ends` is the Unix time at which the contract runs out. A contract that ran out stays until its
-- tenant has heard of it, so the same unit may already stand in a younger row of somebody else.
return [[
CREATE TABLE rentals (
    tenant text NOT NULL,
    unit text NOT NULL,
    ends bigint NOT NULL,
    locked boolean NOT NULL DEFAULT true,
    signed_at timestamptz NOT NULL DEFAULT now(),
    PRIMARY KEY (tenant, unit)
);
CREATE TABLE rental_keys (
    tenant text NOT NULL,
    unit text NOT NULL,
    figure text NOT NULL,
    PRIMARY KEY (tenant, unit, figure),
    FOREIGN KEY (tenant, unit) REFERENCES rentals ON DELETE CASCADE ON UPDATE CASCADE
)
]]
