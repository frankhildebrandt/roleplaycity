-- Cabinet order also fixes the append-only article indices in character profiles.
local packs = {
    {"Slate", 0x34576a}, {"Ruby", 0xa42d27}, {"Mist", 0x337666},
    {"Crown", 0x956426}, {"Cut", 0x313644}, {"Spindle", 0x753c30},
}
local Cigarettes = {stock = {}}

for i, pack in ipairs(packs) do
    local id = "smoke" .. pack[1]:lower()
    Cigarettes.stock[i] = id
    Cigarettes[i] = {id = id, name = pack[1] .. " · 20er", price = 800, grams = 25,
        stack = true, kind = "Zigaretten", color = pack[2]}
end

return Cigarettes
