-- The pseudonyms of figures that do not have the name of their account. Accounts of the gateway only consist of capital
-- letters and digits, so none of them can look like these.
local Alias = {}
local guest, extra = "gast-", "neben-"

local function hash(text)
    local first, second = 7, 41
    for i = 1, #text do
        first = (first * 131 + text:byte(i)) % 1048573
        second = (second * 257 + text:byte(i)) % 1048571
    end
    return ("%05x%05x"):format(first, second)
end

-- A guest role. It follows from the name of the role, so the same stranger has the same phone number on another evening.
function Alias.role(name)
    return guest .. hash(name)
end

-- A further figure of an account, counted from two.
function Alias.figure(account, number)
    return extra .. hash(account .. "/" .. number)
end

-- Whether this is a guest role. It also recognises the key of a figure, which begins with the pseudonym.
function Alias.isRole(name)
    return name:sub(1, #guest) == guest
end

return Alias
