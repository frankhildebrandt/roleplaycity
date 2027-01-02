-- Addresses of Packet Row. Everybody picks the part before the @ once, the rest is the same for all.
local Address = {least = 3, most = 20, domain = "@packetrow.klint"}

function Address.valid(name)
    return #name >= Address.least and #name <= Address.most
        and name:find("^[a-z0-9][a-z0-9._-]*[a-z0-9]$") ~= nil
end

-- What somebody typed, with or without the domain and in any case. Returns nil if it cannot be an address. The pattern
-- takes long for a long row of blanks, so look at the length first.
function Address.read(text)
    if #text > 64 then return end
    local name = text:lower():match("^%s*(.-)%s*$")
    if name:sub(-#Address.domain) == Address.domain then name = name:sub(1, -#Address.domain - 1) end
    return Address.valid(name) and name or nil
end

return Address
