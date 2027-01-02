-- The rights of a business get a column of their own, since the previous server would drop all rights of a rank over one
-- that it does not know. Money and goods lie in the accounts beside the profiles.
return [[
ALTER TABLE job_ranks ADD COLUMN business text NOT NULL DEFAULT ''
]]
