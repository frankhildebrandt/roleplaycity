local Dressing = require("games.linden.editor.dressing")
local Finish = require("games.linden.closet.finish")
local Kinds = require("games.linden.closet.kinds")
local Look = require("games.linden.character.look")
local Materials = require("games.linden.character.materials")
local Pieces = require("games.linden.character.separates")
local symbols = require("games.linden.symbols")

-- The content of a piece fixes everything its maker chose: kind, cut, colours, patterns and finish.
-- One symbol names the kind and two each value. Trailing originals are left out, so equal pieces share one code.
local Piece = {}

local function pack(value)
    return symbols[math.floor((value - 1) / 64)] .. symbols[(value - 1) % 64]
end

local function unpackValue(code, at)
    local high, low = symbols.index[code:byte(at)], symbols.index[code:byte(at + 1)]
    return high and low and high * 64 + low + 1
end

-- Write the piece of a kind that holds these fields. The cut may come from any place of the kind.
function Piece.encode(kind, fields, place)
    local code, last = {kind.symbol}, 1
    for i, field in ipairs(kind) do
        local value = fields[i == 1 and place or field] or 1
        if value > 1 and field == kind.key .. "Cloth" and value == Materials.original(kind.key, fields[place or kind.key]) then
            value = 1
        end
        code[i + 1] = pack(value)
        if value > 1 then last = i + 1 end
    end
    local finish = fields[Finish.field[kind.key]]
    return table.concat(code, "", 1, last) .. (finish and "~" .. finish or "")
end

-- Return the kind and its fields, or nil for anything that is not a complete, canonical piece.
function Piece.decode(content)
    if type(content) ~= "string" or #content > 64 then return end
    local base, finish = content:match("^([%w_%-]+)~?(.*)$")
    local kind = base and Kinds.bySymbol[base:sub(1, 1)]
    if not kind or #base % 2 ~= 1 or #base > 1 + 2 * #kind then return end
    local fields = {}
    for i, field in ipairs(kind) do
        local at = 2 * i
        local value = at > #base and 1 or unpackValue(base, at)
        if not value or value > Look.limits[field] then return end
        fields[field] = value
    end
    if Kinds.free(kind, fields[kind.key]) then return end
    if finish ~= "" then
        local field = Finish.field[kind.key]
        if not field or not Finish.decode(finish) then return end
        fields[field] = finish
    end
    if Piece.encode(kind, fields) == content then return kind, fields end
end

-- Return the piece worn on one place of the expanded look, or nil while the place is free.
function Piece.worn(view, kind, place)
    if not Kinds.free(kind, view[place]) then return Piece.encode(kind, view, place) end
end

-- Put a piece on like any other garment, then set everything its maker fixed.
function Piece.wear(look, content, place)
    local kind, fields = Piece.decode(content)
    place = place or kind.key
    Dressing.set(look, place, fields[kind.key])
    for i = 2, #kind do look[kind[i]] = fields[kind[i]] end
    local finish = Finish.field[kind.key]
    if finish then look[finish] = fields[finish] end
end

function Piece.remove(look, kind, place)
    Dressing.set(look, place or kind.key, kind.empty)
end

-- Visit every place of a look with its kind and the piece worn there.
function Piece.each(look, visit)
    local view = Pieces.view(look)
    for _, kind in ipairs(Kinds) do
        for _, place in ipairs(kind.places) do visit(kind, place, Piece.worn(view, kind, place)) end
    end
end

return Piece
