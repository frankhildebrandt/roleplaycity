local Clothing = require("games.linden.character.clothing")
local Text = require("games.linden.social.text")
local Words = require("games.linden.closet.words")

-- Names of finished pieces. The limit counts letters, so umlauts cost the same as any other.
local Name = {limit = 48}
local base = {
    ["ä"] = "a", ["ö"] = "o", ["ü"] = "u", ["Ä"] = "a", ["Ö"] = "o", ["Ü"] = "u", ["ß"] = "ss",
    ["é"] = "e", ["è"] = "e", ["ê"] = "e", ["á"] = "a", ["à"] = "a", ["â"] = "a", ["ó"] = "o", ["ò"] = "o",
    ["í"] = "i", ["ì"] = "i", ["ú"] = "u", ["ù"] = "u", ["ç"] = "c", ["ñ"] = "n",
}
local disguise = {["0"] = "o", ["1"] = "i", ["3"] = "e", ["4"] = "a", ["5"] = "s", ["7"] = "t", ["$"] = "s", ["@"] = "a", ["!"] = "i"}

function Name.valid(name)
    return type(name) == "string" and Text.valid(name) and Text.length(name) <= Name.limit
        and name == Text.trim(name) and not name:find("  ", 1, true)
end

local function fold(name)
    local plain = name:gsub("[\194-\195][\128-\191]", function(c) return base[c] or c end):lower()
    return plain
end

local function letters(word)
    return (word:gsub(".", function(c) return disguise[c] end):gsub("[^a-z]", ""))
end

local function single(word)
    local last
    return (word:gsub(".", function(c)
        local again = c == last
        last = c
        return again and "" or c
    end))
end

local function banned(word)
    local short = single(word)
    for _, whole in ipairs(Words.whole) do
        if word == whole or short == whole then return true end
    end
    for _, stem in ipairs(Words.stems) do
        if word:find(stem, 1, true) or short:find(stem, 1, true) then return true end
    end
    return false
end

-- A word spelled out in single letters counts as one word.
function Name.clean(name)
    if not Name.valid(name) or Text.length(name) < 3 or not name:find("%a") then return false end
    local spelled = ""
    for word in (fold(name) .. " "):gmatch("([^ %-/]+)[ %-/]") do
        word = letters(word)
        if #word > 1 then
            if banned(word) or banned(spelled) then return false end
            spelled = ""
        else
            spelled = spelled .. word
        end
    end
    return not banned(spelled)
end

function Name.cut(kind, fields)
    return Clothing.labels[kind.key][fields[kind.key]]
end

return Name
