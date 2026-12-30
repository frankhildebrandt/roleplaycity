local Finish = require("games.linden.closet.finish")
local Kinds = require("games.linden.closet.kinds")
local Name = require("games.linden.closet.name")
local Piece = require("games.linden.closet.piece")
local Article = {}

-- List the kinds whose cut a row of fields names. A bikini holds two pieces, most rows just one.
local function kinds(fields)
    local found = {}
    for _, kind in ipairs(Kinds) do
        local cut = fields[kind.key]
        if cut and not Kinds.free(kind, cut) then found[#found + 1] = kind end
    end
    return found
end

local function each(kind, fields)
    local own = {[kind.key] = fields[kind.key], [Finish.field[kind.key] or ""] = fields[Finish.field[kind.key] or ""]}
    for i = 2, #kind do own[kind[i]] = fields[kind[i]] end
    return own
end

-- Describe a finished piece on sale. The price is in whole cents and may depend on its kind.
function Article.list(maker, name, fields, price)
    local list, found = {}, kinds(fields)
    for _, kind in ipairs(found) do
        local title = #found > 1 and name .. (kind.key == "swimTop" and " · Oberteil" or " · Unterteil") or name
        assert(Name.valid(title), title)
        local content = Piece.encode(kind, each(kind, fields))
        assert(Piece.decode(content), title)
        list[#list + 1] = {
            kind = kind, cut = fields[kind.key], maker = maker, name = title, content = content,
            price = type(price) == "function" and price(kind) or price,
        }
    end
    assert(#list > 0, name)
    return list
end

return Article
