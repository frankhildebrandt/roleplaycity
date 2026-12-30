-- Every sewn garment can be cut from another cloth and be made thinner. Saved indices, append only.
local Materials = {
    slots = {"top", "bottom", "skirt", "dress", "shorts", "vest", "shirt", "trousers"},
    names = {
        "Wie genäht", "Fein · Batist", "Jersey", "Grob · Leinen", "Strick", "Denim", "Samt",
        "Satin", "Seide", "Leder", "Lack", "Latex",
    },
    stages = {"Blickdicht", "Kaum", "Dezent", "Dünn", "Sehr dünn", "Hauchdünn"},
    -- The saved sheerness has one more choice than the slider. The first one follows the cloth.
    room = 7,
    fields = {},
}
local shares = {0, 0.15, 0.30, 0.45, 0.60, 0.80}
local usual = {[2] = 3, [4] = 2, [9] = 2}
local solid = {[5] = true, [6] = true, [7] = true, [10] = true, [11] = true, [12] = true}

-- Light shirts and blouses are thin from the start. All other cuts stay opaque until their owner changes them.
local thin = {}
for _, cut in ipairs({10, 11, 20, 21, 22, 23, 25, 31, 32, 33}) do thin[cut] = true end

-- These cuts already use the second texture for a print of their own.
local printed = {top = {[226] = true}, dress = {[120] = true}}

for _, slot in ipairs(Materials.slots) do
    Materials.fields[#Materials.fields + 1] = slot .. "Cloth"
    Materials.fields[#Materials.fields + 1] = slot .. "Sheer"
end

-- Hide, pile, heavy yarn and rubber never let light through.
function Materials.opaque(look, slot)
    return solid[look[slot .. "Cloth"]] or printed[slot] ~= nil and printed[slot][look[slot]] == true
end

-- Return the visible step of the slider, including the usual one of an untouched garment.
function Materials.stage(look, slot)
    if Materials.opaque(look, slot) then return 1 end
    local chosen = look[slot .. "Sheer"] or 1
    if chosen > 1 then return chosen - 1 end
    local cloth = look[slot .. "Cloth"] or 1
    return cloth == 1 and slot == "top" and thin[look.top] and 3 or usual[cloth] or 1
end

-- Surface 15 reads the cloth from the red channel and the sheerness from the green one.
function Materials.dress(look, worn, below)
    for slot, part in pairs(worn) do
        local share = shares[Materials.stage(look, slot)]
        part.accent = ((look[slot .. "Cloth"] or 1) - 1) * 65536 + math.floor(share * 255 + 0.5) * 256
        if share > 0 then part.texture = below(slot) end
    end
end

return Materials
