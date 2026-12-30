local Article = require("games.linden.closet.article")
local Closet = require("games.linden.closet")
local Dressing = require("games.linden.editor.dressing")
local Kinds = require("games.linden.closet.kinds")
local Look = require("games.linden.character.look")
local Piece = require("games.linden.closet.piece")

-- The plain first wardrobe. Everything with more character waits in the shops.
local Basics = {}
local byContent, outfits = {}, {top = {}, legs = {}, bra = {}, base = {}, socks = {}, shoes = {}}

local function add(group, name, fields)
    local article = Article.list("grundton", name, fields, 0)[1]
    assert(not byContent[article.content], name)
    Basics[#Basics + 1], byContent[article.content] = article, article
    if group then table.insert(outfits[group], article) end
end

add("top", "Weißes T-Shirt", {outfit = 4, shirtColor = 18})
add("top", "Schwarzes T-Shirt", {outfit = 4, shirtColor = 4})
add("top", "Graues Sweatshirt", {outfit = 5, shirtColor = 22})
add("top", "Marineblaues Sweatshirt", {outfit = 5, shirtColor = 31})
add("top", "Helles Hemd", {outfit = 1, shirtColor = 19})
add("top", "Weißes Shirt mit U-Ausschnitt", {top = 21, topColor = 17})
add("top", "Graues V-Shirt", {top = 20, topColor = 21})
add("top", "Schwarzes Henley", {top = 40, topColor = 3})
add("legs", "Blaue Jeans", {bottom = 26, bottomColor = 30, bottomPrint = 74})
add("legs", "Schwarze Jeans", {bottom = 27, bottomColor = 23, bottomPrint = 73})
add("legs", "Sandfarbene Chino", {bottom = 31, bottomColor = 5})
add("legs", "Graue Jogginghose", {bottom = 11, bottomColor = 21})
add(nil, "Kurze Jeans", {bottom = 39, bottomColor = 30, bottomPrint = 74})
add(nil, "Schwarzer Bleistiftrock", {skirt = 10, skirtColor = 3})
add(nil, "Marineblaue A-Linie", {dress = 2, dressColor = 30})
add(nil, "Grauer Zip-Hoodie", {coat = 27, coatColor = 21})
add("bra", "Weißes Bustier", {bra = 2, braColor = 17})
add("bra", "Schwarzes Bustier", {bra = 2, braColor = 3})
add("base", "Weißer Slip", {briefs = 5, briefsColor = 17})
add("base", "Schwarzer Slip", {briefs = 5, briefsColor = 3})
add(nil, "Schwarze Boxershorts", {lower = 4})
add(nil, "Marineblaue Boxershorts", {lower = 1})
add(nil, "Weißes Unterhemd", {vest = 2, vestColor = 17})
add("socks", "Weiße Socken", {socks = 2})
add("socks", "Anthrazitfarbene Socken", {socks = 1})
add("shoes", "Weiße Sneaker", {shoeCut = 6, shoeColor = 17, shoeAccent = 18})
add("shoes", "Schwarze Sneaker", {shoeCut = 6, shoeColor = 3, shoeAccent = 17})
add("shoes", "Braune Schnürschuhe", {shoes = 3})
add(nil, "Schwarze Sandalen", {shoeCut = 21, shoeColor = 3, shoeAccent = 3})

local bare = {outfit = 8, trousers = 8, lower = 5, socks = 4, shoes = 4, bra = 17, mascotHead = 1}

-- Take every garment off. The body and face stay as they are.
function Basics.strip(look)
    for _, kind in ipairs(Kinds) do
        for _, field in ipairs(kind) do look[field] = 1 end
        for _, place in ipairs(kind.places) do look[place] = bare[kind.key] or 1 end
    end
    for field in pairs(Kinds.worn) do look[field] = 1 end
end

-- Dress a new figure from top to toe. Equal picks always give the same outfit.
function Basics.dress(look, pick)
    Basics.strip(look)
    local groups = {"top", "legs", "socks", "shoes", "base"}
    if look.body == 2 then groups[#groups + 1] = "bra" end
    for _, group in ipairs(groups) do
        Piece.wear(look, outfits[group][pick(#outfits[group])].content)
    end
    return look
end

-- A new character owns what it chose. Return nil if anything else is worn.
function Basics.closet(code)
    local closet, plain = {}, true
    Piece.each(Look.decode(code), function(_, _, content)
        local article = byContent[content]
        if not content or Closet.owns(closet, content) then return end
        if not article then plain = false return end
        closet[#closet + 1] = {content = content, maker = article.maker, name = article.name}
    end)
    return plain and closet or nil
end

return Basics
