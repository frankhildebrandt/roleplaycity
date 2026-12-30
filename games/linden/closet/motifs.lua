-- Appliques the tailor keeps in stock. The numbers are saved, so only append.
-- scripts/characters/appliques.py bakes the relief of each key into assets/characters/appliques.glb.
local chest = {chestL = true, chestR = true}
local wide = {back = true}
local edge = {front = true}
local both = {chestL = true, chestR = true, back = true}

local Motifs = {
    {"none", "Ohne", {chestL = true, chestR = true, front = true, back = true}},
}

local index = {}
local function add(key, name, places)
    Motifs[#Motifs + 1] = {key, name, places}
    index[key] = #Motifs
end
Motifs.index = index
index.none = 1

function Motifs.fits(motif, place)
    return motif ~= nil and Motifs[motif] ~= nil and Motifs[motif][3][place] == true
end

return Motifs
