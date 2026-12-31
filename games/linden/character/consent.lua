-- Who accepted the rules of the server, above all that anybody may stream. The answer belongs to the account, so a new
-- figure does not ask again. A higher version asks everybody once more.
local Consent = {version = 1}
Consent.__index = Consent

function Consent.new(database)
    local self = setmetatable({database = database, accounts = {}}, Consent)
    for _, row in ipairs(database and database:read(
        "SELECT account FROM consents WHERE version = " .. Consent.version) or {}) do self.accounts[row[1]] = true end
    return self
end

function Consent:has(account)
    return self.accounts[account] == true
end

function Consent:keep(account)
    if self.accounts[account] then return end
    self.accounts[account] = true
    if self.database then
        self.database:write([[INSERT INTO consents (account, version, agreed_at) VALUES ($1, $2, to_timestamp($3))
            ON CONFLICT DO NOTHING]], account, Consent.version, ("%.0f"):format(clock.unix()))
    end
end

return Consent
