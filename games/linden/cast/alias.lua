-- The pseudonyms of figures that do not have the name of their account. Accounts of the gateway only consist of capital
-- letters and digits, so none of them can look like these.
local Alias = {guest = "gast-", extra = "neben-"}

local function hash(text)
    local first, second = 7, 41
    for i = 1, #text do
        first = (first * 131 + text:byte(i)) % 1048573
        second = (second * 257 + text:byte(i)) % 1048571
    end
    return ("%05x%05x"):format(first, second)
end

-- A guest role. It follows from the name of the role, so the same stranger has the same phone number on another evening.
function Alias.of(name)
    return Alias.guest .. hash(name)
end

-- A further figure of an account, counted from two.
function Alias.figure(account, number)
    return Alias.extra .. hash(account .. "/" .. number)
end

-- Also recognises the key of a figure, which begins with the pseudonym.
function Alias.is(name)
    return name:sub(1, #Alias.guest) == Alias.guest
end

return Alias
