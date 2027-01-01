-- The till sits halfway along the guest edge. Offsets point from the guest to the till.
local function left(length)
    return function(dx, dz) return dx < 0 and math.abs(dz) <= length / 2 end
end

local function back(dx, dz)
    return dz < 0 and math.abs(dx) <= 4.4 / 2
end

return {
    {id = "rubyrooms", x = -4.12 + 0.45, z = -3.2, serves = left(3.6),
        label = "Tresen links am Eingang", stock = {"beer", "spirit", "water"}},
    {id = "aftercut", x = -4.6 + 0.45, z = -4.8, serves = left(5.4),
        label = "Tresen links vor der Tanzfläche", stock = {"water", "beer"}},
    {id = "velvetfinch", x = -4.05, z = -14.8 + 0.42, serves = back,
        label = "Tresen hinten links", stock = {"coffee", "spirit", "water"}},
    {id = "klintsaltlight", x = 4.2 + 0.4, z = -13, serves = left(9),
        label = "Lange Bar im Nordflügel", stock = {"water", "coffee", "cola", "beer", "spirit", "pastry"}},
}
