-- The name somebody entered in the phone. Without a row the role name counts, an empty name shows the number only.
return [[
CREATE TABLE phone_profiles (
    number integer PRIMARY KEY REFERENCES phones ON DELETE CASCADE,
    name text NOT NULL
)
]]
