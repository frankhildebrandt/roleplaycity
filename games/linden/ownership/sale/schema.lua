-- Who passed a private car on to whom, with the names they had at that moment. The register of the police keeps them
-- even if one of the figures starts over. An older server ignores this table and still reads the owner from `cars`.
return [[
CREATE TABLE car_sales (
    id bigint PRIMARY KEY,
    plate text NOT NULL,
    seller text NOT NULL,
    buyer text NOT NULL,
    seller_name text NOT NULL,
    buyer_name text NOT NULL,
    at timestamptz NOT NULL
)
]]
