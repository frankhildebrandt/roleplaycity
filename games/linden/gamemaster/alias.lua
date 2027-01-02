-- The pseudonym of a guest role. It follows from the name of the role, so the same stranger has the same phone number on
-- another evening. Accounts of the gateway only consist of capital letters and digits.
local Alias = {prefix = "gast-"}

function Alias.of(name)
    local first, second = 7, 41
    for i = 1, #name do
        first = (first * 131 + name:byte(i)) % 1048573
        second = (second * 257 + name:byte(i)) % 1048571
    end
    return ("%s%05x%05x"):format(Alias.prefix, first, second)
end

-- Also recognises the key of a figure, which begins with the pseudonym.
function Alias.is(name)
    return name:sub(1, #Alias.prefix) == Alias.prefix
end

return Alias
