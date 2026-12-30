-- Appliques the tailor keeps in stock. The numbers are saved, so only append.
-- Each key names a drawing in games/linden/character/motifs.
local edge = {front = true}
local both = {chestL = true, chestR = true, back = true}

local places = {chestL = true, chestR = true, front = true, back = true}

local Motifs = {{"none", "Ohne", places}, places = places}

local index = {}
local function add(key, name, places)
    Motifs[#Motifs + 1] = {key, name, places}
    index[key] = #Motifs
end
Motifs.index = index
index.none = 1

for _, emblem in ipairs({{"raven", "Rabe"}, {"guitar", "Gitarre"}, {"hourglass", "Sanduhr"}, {"ram", "Widder"},
        {"lightning", "Blitz"}, {"wave", "Brandung"}, {"moth", "Nachtfalter"}, {"record", "Schallplatte"},
        {"fox", "Fuchs"}, {"anchor", "Anker"}, {"star", "Stern"}}) do
    add(emblem[1], emblem[2], both)
end
add("studs", "Nietenreihe", edge)
add("braid", "Zackenlitze", edge)
add("ribbon", "Ripsband", edge)

function Motifs.fits(motif, place)
    return motif ~= nil and Motifs[motif] ~= nil and Motifs[motif][3][place] == true
end

return Motifs
