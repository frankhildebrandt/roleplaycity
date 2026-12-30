local Closet = require("games.linden.closet")
local Dressing = require("games.linden.editor.dressing")
local Finish = require("games.linden.closet.finish")
local Kinds = require("games.linden.closet.kinds")
local Look = require("games.linden.character.look")
local Name = require("games.linden.closet.name")
local Piece = require("games.linden.closet.piece")
local Protocol = require("engine.protocol")

local function dressed(choices)
    local look = Look.neutral()
    for _, choice in ipairs(choices) do Dressing.set(look, choice[1], choice[2]) end
    return look
end

-- Every cut of every kind forms one canonical piece, including the highest saved number.
for _, kind in ipairs(Kinds) do
    for cut = 1, Look.limits[kind.key] do
        if not Kinds.free(kind, cut) then
            local fields = {[kind.key] = cut}
            for i = 2, #kind do fields[kind[i]] = Look.limits[kind[i]] end
            local content = Piece.encode(kind, fields)
            local found, read = Piece.decode(content)
            assert(found == kind and #content <= 64, kind.key)
            for _, field in ipairs(kind) do assert(read[field] == fields[field], field) end
            assert(Name.valid(Name.cut(kind, fields)), Name.cut(kind, fields))
        else
            assert(not Piece.decode(Piece.encode(kind, {[kind.key] = cut})), kind.key)
        end
    end
end
for _, bad in ipairs({"", "~", "0", "z01", "0__", "001~", "001~x", "00100", "001000000", "0010000000000", "!01"}) do
    assert(not Piece.decode(bad), bad)
end

-- A finish has exactly one spelling and survives the whole public state.
local all = {
    main = {color = 0, cloth = 3}, trim = {color = 5, cloth = 1}, accent = {color = 0, cloth = 15},
    metal = {color = 17, cloth = 21}, chestL = {motif = 1, color = 0, cloth = 1},
    back = {motif = 1, color = 0, cloth = 1},
}
local code = assert(Finish.encode(all))
assert(Finish.encode(assert(Finish.decode(code))) == code)
assert(not Finish.encode({trim = {color = 0, cloth = 1}}))
for _, bad in ipairs({"m", "m000", "t000", "t005t005", "a050t050", code .. "0", code:sub(1, -2), "x000", "h002"}) do
    assert(not Finish.decode(bad), bad)
end
local look = dressed({{"coat", 49}, {"coatColor", 4}, {"dress", 1}})
local plain = Look.encode(look)
assert(not plain:find("~", 1, true))
look.coatFinish = code
local full = Look.encode(look)
assert(full:sub(1, #plain) == plain and Look.valid(full) and Look.decode(full).coatFinish == code)
assert(Look.encode(Look.decode(full)) == full)
for _, bad in ipairs({plain .. "~", plain .. "~0", plain .. "~3" .. code, full .. "~0" .. code, plain .. "~zz"}) do
    assert(not Look.valid(bad), bad)
end
local rich = {}
for _, field in ipairs(Finish.fields) do rich[#rich + 1] = "~0" .. code end
assert(require("games.linden.character.details").longest + #table.concat(rich) + 32 <= Protocol.stateLimit)
Dressing.set(look, "coat", 1)
assert(Look.encode(look):find("~", 1, true) == nil)

-- Migration keeps exactly the worn clothes, also when a published code combines several of them.
local old = Look.neutral()
old.outfit, old.trousers, old.ringL1, old.ringR3, old.coatClosure = 3, 3, 4, 4, 1
local closet = Closet.from(Look.encode(old))
local kinds = {}
for _, piece in ipairs(closet) do
    assert(piece.maker == "-" and Closet.owns(closet, piece.content))
    local kind = Piece.decode(piece.content)
    kinds[kind.key] = (kinds[kind.key] or 0) + 1
end
assert(kinds.jacket == 1 and kinds.trousers == 1 and kinds.ringL1 == 1 and not kinds.outfit)
assert(Closet.accepts(closet, old, old))

-- Pieces go on and off freely. A new colour of an owned cut is another piece, and so is a new finish.
local bare = Look.decode(Look.encode(old))
Dressing.set(bare, "jacket", 1)
Dressing.set(bare, "ringL1", 1)
assert(Closet.accepts(closet, old, bare) and Closet.accepts(closet, bare, old))
bare.ringL5 = 4
assert(Closet.accepts(closet, old, bare))
bare.ringL5 = 5
assert(not Closet.accepts(closet, old, bare))
local dyed = Look.decode(Look.encode(old))
Dressing.set(dyed, "jacket", 3)
dyed.jacketColor = 9
assert(not Closet.accepts(closet, old, dyed))
dyed.jacketColor, dyed.jacketFinish = 1, "t050"
assert(not Closet.accepts(closet, old, dyed))
local salon = Look.decode(Look.encode(old))
salon.hair = 5
assert(not Closet.accepts(closet, old, salon) and Closet.accepts(closet, old, salon, true))

-- The saved list is all or nothing.
local bought = {content = Piece.encode(Kinds.byField.coat, {coat = 49, coatColor = 9}), maker = "tide-9",
    name = "Rabenflügel · Größe Ü"}
local more = Closet.with(closet, bought)
assert(#more == #closet + 1 and Closet.has(more, bought) and not Closet.has(closet, bought))
local text = Closet.encode(more)
assert(Closet.encode(assert(Closet.decode(text))) == text and #assert(Closet.decode("")) == 0)
for _, bad in ipairs({text:sub(1, -2), text .. "\n", text .. "001 - \n", text .. "001 M X\n", "001 -  X\n"}) do
    assert(not Closet.decode(bad), bad)
end

for _, name in ipairs({"Nachtblauer Kurzblazer", "Torpedo Weste", "Weniger ist mehr", "Minutenjacke", "Faszination",
                       "Jacke 47", "Kapitän Dicke Wolle", "Schuh Hell"}) do
    assert(Name.clean(name), name)
end
for _, name in ipairs({"", "ab", " Jacke", "Jacke ", "Zwei  Lücken", "123", ("x"):rep(49), "Jacke\nneu", "Hitler Jacke",
                       "H1tl3r", "n a z i", "N-A-Z-I", "Schlaaampe", "fuuuck", "Arsch", "Jacke 日"}) do
    assert(not Name.clean(name), name)
end
require("tests.closet_migration")
