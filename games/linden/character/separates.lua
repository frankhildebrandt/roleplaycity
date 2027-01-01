local Corvane = require("games.linden.character.corvane")

-- The original swim and outfit numbers remain valid in profiles and in the owner's bit set.
local Pieces = {
    colors = {
        lower = {0x233d61, 0xa5422e, 0x344c6c, 0x23252d, 0x565e68},
        socks = {0x303138, 0xe7e5df, 0x213554},
        gloves = {[2] = 0x252328, [3] = 0x71412d, [4] = 0x727978},
    },
    suits = {1, 21, 22, 23, 11, 16, 17},
    pairs = {1, 5, 6, 7, 8, 9, 10, 12, 13, 14, 15, 18, 19, 20},
    shirts = {8, 1, 4, 5, 6},
    vests = {"Ohne Unterhemd", "Klassisch", "Feinripp", "Doppelripp", "Racerback", "V-Unterhemd", "Kurzarm",
        "Karree-Hemd", "Thermo-Raglan", "Seidenträger", "Knopfsteg · Henleyhemd", "Breitwasser · U-Boot-Shirt",
        "Tiefgang · Tiefes V", "Bramsegel · Rudertop", "Tragwerk · Achselhemd",
        "Waschtag · Unterziehshirt", "Froststeg · Waffelshirt", "Basslinie · Kompressionsshirt"},
    shorts = {
        "Ohne Überziehshorts", "Laufshorts", "Streetshorts",
        "Schraubfach · Werkshorts", "Freiplatz · Teamshorts", "Türliste · Bundshorts",
        "Teigbank · Kochshorts", "Doppeldeck · Matrosenshorts",
        "Rundengong · Boxshorts",
        "Stadtpark · Bundfaltenbermudas", "Betonwelle · Skate-Jorts", "Stegtritt · Werftshorts",
        "Kreuzgrat · Bouldershorts", "Startfeld · Splitshorts", "Einlass · Festivalshorts",
    },
    -- Only these two shorts were once sold as part of a complete pair of trousers.
    over = {1, 4, 17},
    swimTop = {
        "Ohne Badetop", "Triangel-Top", "Bandeau-Top", "Karree-Top", "Sport-Bikinitop",
        "Retro-Top", "Tankini-Top", "Schwimmtrikot", "Schwimmshirt", "Boardtop",
        "Rashguard", "Schnürtop", "Triangel-Top · Knapp", "Bandeau-Top · Knapp",
    },
    swimBottom = {
        "Ohne Badehose", "Triangel-Slip", "Bandeau-Shorts", "Taillenslip", "Sportshorts",
        "Retro-Shorts", "Tankini-Slip", "Badehose", "Badeboxer", "Boardshorts",
        "Surfshorts", "Schnürslip", "Bindeslip · Knapp", "Bikinislip · Knapp",
        "Wellenkeil · Neoprenshorts",
        "Abstoß · Rennslip", "Sprungturm · Retrotrunk", "Kraulzug · Aquashorts", "Wende · Jammer",
        "Seebad · Badeshorts", "Riffbogen · Surfshorts", "Strömung · Boardshorts", "Ausleger · Segelshorts",
    },
}

-- Klint separates have independent ownership bits. Only complete suits join the suit picker.
for _, item in ipairs(require("games.linden.character.klint.swim")) do
    local name, look = item[1], item[3]
    if look.swim then Pieces.suits[#Pieces.suits + 1] = look.swim end
    if look.swimTop then Pieces.swimTop[look.swimTop] = name end
    if look.swimBottom then Pieces.swimBottom[look.swimBottom] = name end
end

local pairsByCut = {}
for i = 2, #Pieces.pairs do pairsByCut[Pieces.pairs[i]] = i end
local layered = {[21] = 2, [22] = 3, [23] = 4}
local original = {[2] = 21, [3] = 22, [4] = 23}

local sockDyes = {[5] = 21, [6] = 3, [7] = 14, [8] = 30}

-- Reuse the fitted fabric sock. The first 17 material bits already hold print, motif, panel and fit.
function Pieces.sockView(look)
    local dye = sockDyes[look.socks]
    if not dye then return look end
    local color = (look.socksColor or 1) > 1 and look.socksColor or dye + 1
    local knit = (look.socks - 4) * 131072 + (look.body == 2 and 32768 or 0)
    return setmetatable({socks = 1, socksColor = color}, {__index = look}), knit
end

-- Original one-piece codes cover the whole outfit. New selections sit beneath outerwear.
function Pieces.suit(cut)
    return layered[cut]
end

function Pieces.swimNames(names)
    local choices = {}
    for id, name in pairs(names) do choices[id] = name end
    for id, cut in pairs(layered) do choices[id] = names[cut] end
    return choices
end

local shortsByCut, inside = {[4] = 2, [17] = 3}, {[4] = 7, [17] = 5}
function Pieces.individualBottoms(count)
    local cuts = {}
    for i = 1, count do
        if not shortsByCut[i] then cuts[#cuts + 1] = i end
    end
    return cuts
end

function Pieces.fitted(cut)
    return cut == 5 or cut == 6 or cut == 7
end

function Pieces.cropped(cut)
    return cut == 30 or cut == 37 or cut == 42 or cut == 50 or (cut >= 113 and cut <= 117)
        or cut == 224 or cut == 225 or cut == 227 or cut == 228 or (cut >= 250 and cut <= 269) or Corvane.midriff(cut)
end

function Pieces.midriff(cut)
    return cut <= 9 or cut == 11 or cut == 14 or cut == 16 or cut == 280 or Pieces.cropped(cut)
end

function Pieces.isPair(cut)
    return pairsByCut[cut] ~= nil
end

-- A two-piece purchase includes both halves. Buying one half never unlocks the other one.
function Pieces.previous(key, value)
    if key == "swim" and layered[value] then return "swim", layered[value] end
    if key == "swimTop" or key == "swimBottom" then return "swim", Pieces.pairs[value] end
    if key == "swimTopColor" or key == "swimBottomColor" then return "swimColor", value, "swim", Pieces.pairs end
    if key == "swimTopPrint" or key == "swimBottomPrint" then return "swimPrint", value, "swim", Pieces.pairs end
    if key == "shorts" then return "bottom", Pieces.over[value] end
    if key == "shortsColor" then return "bottomColor", value, "bottom", Pieces.over end
    if key == "shortsPrint" then return "bottomPrint", value, "bottom", Pieces.over end
    if key == "bottom" and value == 7 then return "bottom", 4 end
    if key == "bottom" and value == 5 then return "bottom", 17 end
    if key == "jacket" and (value == 2 or value == 3) then return "outfit", value end
    if key == "top" and value == 26 or key == "coat" and value == 22 then return "outfit", 7 end
    if key == "vest" and value == 2 then return "outfit", 8 end
end

-- Expand a released selection only when dressing. Reading, rendering or saving it alone is lossless.
function Pieces.unpack(look)
    local pair = pairsByCut[look.swim]
    if pair or original[look.swim] then
        look.swimTop, look.swimBottom = pair or 1, pair or 1
        if pair then
            look.swimTopColor, look.swimBottomColor = look.swimColor, look.swimColor
            look.swimTopPrint, look.swimBottomPrint = look.swimPrint, look.swimPrint
        end
        look.swim, look.dress, look.costume = original[look.swim] or 1, 1, 1
        look.jacket, look.coat, look.top, look.outfit, look.vest = 1, 1, 1, 8, 1
        look.bottom, look.shorts, look.trousers, look.bra, look.briefs, look.lower = 1, 1, 8, pair and 1 or 17, 1, 5
    elseif look.outfit == 2 or look.outfit == 3 then
        if look.jacket == 1 and look.coat == 1 and look.top == 1 then look.jacket = look.outfit end
        look.outfit = 8
        if look.bra == 1 and look.top == 1 and look.swimTop == 1 and look.vest == 1 then look.vest = 2 end
    elseif look.outfit == 7 then
        if look.top == 1 then
            look.top = 26
            if look.jacket == 1 and look.coat == 1 then look.coat = 22 end
        end
        look.outfit = 8
    elseif look.outfit == 8 and look.bra == 1 and look.swimTop == 1 and look.top == 1 and look.vest == 1 then
        look.vest = 2
    end
    local outer = shortsByCut[look.bottom]
    if outer then
        look.shorts, look.bottom = outer, inside[look.bottom]
        look.shortsColor, look.shortsPrint = look.bottomColor, look.bottomPrint
    end
end

-- Old outfits may appear in several pickers. Do not write to the draft until something is changed.
function Pieces.view(look)
    if not pairsByCut[look.swim] and not original[look.swim] and not shortsByCut[look.bottom]
        and look.outfit ~= 2 and look.outfit ~= 3 and look.outfit ~= 7
        and not (look.outfit == 8 and look.bra == 1 and look.swimTop == 1 and look.top == 1 and look.vest == 1) then
        return look
    end
    local view = setmetatable({}, {__index = look})
    Pieces.unpack(view)
    return view
end

return Pieces
