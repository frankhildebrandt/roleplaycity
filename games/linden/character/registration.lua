local Text = require("games.linden.social.text")
local Registration = {limit = 32}

-- Use the same printable Latin characters as the game fonts, including accents and German umlauts.
function Registration.valid(name, age)
    if type(age) ~= "number" or age % 1 ~= 0 or age < 18 or age > 99 then return false end
    if type(name) ~= "string" or #name > 2 * Registration.limit or not Text.valid(name) then return false end
    if Text.length(name) < 2 or Text.length(name) > Registration.limit then return false end
    local letters = name:gsub("\195[\128-\150\152-\182\184-\191]", "a")
    if letters:find("[^A-Za-z '%-]") or letters:find("[' %-][' %-]") then return false end
    return letters:match("^%a.*%a$") ~= nil
end

return Registration
