-- The numbers of the articles that the project leadership creates in the game. They lie far behind the fixed list of
-- economy/goods.lua and end with the last number that fits into two symbols. Nobody gives a number away twice, so this
-- is also how many articles can ever be created.
local Numbers = {first = 2048, last = 4095}
local floor = math.floor

-- The name of an article in the code. It has letters only, like all names that appear in requests.
function Numbers.id(index)
    local n, letters = index - Numbers.first, {}
    for i = 3, 1, -1 do
        letters[i], n = string.char(97 + n % 26), floor(n / 26)
    end
    return "neu" .. table.concat(letters)
end

-- The number behind a name or a number, or nothing if it lies outside of this range.
function Numbers.index(key)
    if type(key) == "string" then
        local a, b, c = key:match("^neu(%l)(%l)(%l)$")
        if not a then return end
        key = Numbers.first + ((a:byte() - 97) * 26 + b:byte() - 97) * 26 + c:byte() - 97
    end
    if type(key) == "number" and key % 1 == 0 and key >= Numbers.first and key <= Numbers.last then return key end
end

return Numbers
