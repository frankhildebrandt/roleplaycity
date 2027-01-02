-- The figures of accounts that have more than one. `key` is the name of the profile and begins the key of the figure
-- everywhere else. An older server ignores this table and goes on with the first figure of each account.
return [[
CREATE TABLE characters (
    account text NOT NULL,
    number integer NOT NULL,
    key text NOT NULL UNIQUE,
    name text NOT NULL,
    main boolean NOT NULL,
    PRIMARY KEY (account, number)
)
]]
