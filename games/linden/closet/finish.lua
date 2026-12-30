local Cloths = require("games.linden.character.cloths")
local Palette = require("games.linden.palette")
local Motifs = require("games.linden.closet.motifs")
local symbols = require("games.linden.symbols")

-- The tailor's choices for one piece: up to four zones and an applique on each of its places.
-- A code lists only what differs from the cut, always in this order, so equal finishes share one code.
local Finish = {
    zones = {{"main", "m"}, {"trim", "t"}, {"accent", "a"}, {"metal", "h"}},
    places = {{"chestL", "L"}, {"chestR", "R"}, {"front", "F"}, {"back", "B"}},
    -- The kinds sewn from the shared fabric sheet, with the symbol that introduces each one in a look.
    slots = {
        {"coat", "0"}, {"jacket", "1"}, {"top", "2"}, {"vest", "4"}, {"dress", "5"}, {"costume", "6"}, {"swim", "7"},
        {"bottom", "8"}, {"skirt", "9"}, {"shorts", "A"}, {"bra", "C"}, {"briefs", "D"}, {"swimTop", "F"},
        {"swimBottom", "G"}, {"armwear", "S"},
    },
    fields = {}, field = {},
}
local parts, bySymbol, slotOf = {}, {}, {}
for _, zone in ipairs(Finish.zones) do parts[#parts + 1] = {name = zone[1], symbol = zone[2], size = 3} end
for _, place in ipairs(Finish.places) do parts[#parts + 1] = {name = place[1], symbol = place[2], size = 5} end
for i, part in ipairs(parts) do part.index, bySymbol[part.symbol] = i, part end
for i, slot in ipairs(Finish.slots) do
    local field = slot[1] .. "Finish"
    Finish.fields[i], Finish.field[slot[1]], slotOf[slot[2]] = field, field, i
end

local function write(value)
    return symbols[math.floor(value / 64)] .. symbols[value % 64]
end

local function read(code, at)
    local high, low = symbols.index[code:byte(at)], symbols.index[code:byte(at + 1)]
    return high and low and high * 64 + low
end

-- Colour 0 matches the main cloth. Motif 1 leaves a place empty, an absent place keeps the original applique.
local function encodePart(part, choice)
    local color, cloth, motif = choice.color or 0, choice.cloth or 1, choice.motif
    if part.size == 3 and color == 0 and cloth == 1 then return "" end
    return part.symbol .. (motif and write(motif) or "") .. write(color) .. symbols[cloth - 1]
end

-- Return nil for an untouched cut.
function Finish.encode(finish)
    local code = ""
    for _, part in ipairs(parts) do
        if finish[part.name] then code = code .. encodePart(part, finish[part.name]) end
    end
    return code ~= "" and code or nil
end

local function valid(part, choice)
    if not choice.color or choice.color > #Palette.palette or not Cloths.names[choice.cloth]
        or not Cloths.suits(part.name, choice.cloth) then return false end
    if part.name == "main" then return choice.color == 0 end
    if part.size == 3 then return true end
    return Motifs.fits(choice.motif, part.name) and (choice.motif > 1 or choice.color == 0 and choice.cloth == 1)
end

-- Return nil unless the code is complete, known and in its only spelling.
function Finish.decode(code)
    local finish, at, last = {}, 1, 0
    while at <= #code do
        local part = bySymbol[code:sub(at, at)]
        if not part or part.index <= last or at + part.size > #code then return end
        local motif = part.size == 5 and read(code, at + 1) or nil
        local start = at + part.size - 2
        local cloth = symbols.index[code:byte(start + 2)]
        local choice = {motif = motif, color = read(code, start), cloth = cloth and cloth + 1}
        if not valid(part, choice) then return end
        finish[part.name], last, at = choice, part.index, at + part.size + 1
    end
    if Finish.encode(finish) == code then return finish end
end

-- Append the finished pieces of a look behind its cuts. Untouched looks keep their published code.
-- An empty place drops the finish of the piece it held before.
function Finish.write(look)
    local codes = {}
    for i, slot in ipairs(Finish.slots) do
        local code = look[Finish.fields[i]]
        if code and look[slot[1]] > 1 then
            assert(Finish.decode(code), slot[1])
            codes[#codes + 1] = "~" .. slot[2] .. code
        end
    end
    return table.concat(codes)
end

-- Split a look into its cuts and finishes. Return nil as soon as one of them is unknown.
function Finish.read(code, look)
    local base, rest = code:match("^([^~]*)(.*)$")
    local last = 0
    while rest ~= "" do
        local symbol, finish, tail = rest:match("^~(.)([^~]+)(.*)$")
        local slot = slotOf[symbol]
        if not slot or slot <= last or not Finish.decode(finish) then return end
        if look then look[Finish.fields[slot]] = finish end
        last, rest = slot, tail
    end
    return base
end

function Finish.same(a, b)
    for _, field in ipairs(Finish.fields) do
        if a[field] ~= b[field] then return false end
    end
    return true
end

return Finish
