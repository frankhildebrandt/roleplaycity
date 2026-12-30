-- How deep and how wide the folds of a garment are, in millimetres. Thin cloth gathers in many fine folds, thick cloth
-- in a few coarse ones. Leather and tight sportswear hardly give. Whatever is not listed keeps its shape: skirts,
-- corsets, swimwear, armour, plush, gloves, socks, shoes and belts.
local styles = {
    fine = {4.0, 20}, shirt = {5.6, 27}, knit = {8.0, 42}, tight = {1.8, 17},
    denim = {5.8, 28}, slim = {3.6, 21}, wide = {9.0, 42},
    suit = {6.4, 36}, coat = {9.5, 52}, leather = {3.6, 62},
}

local usual = {
    upper = "shirt", top = "shirt", vest = "fine", dress = "fine", duty = "shirt", costume = "suit",
    trousers = "denim", denim = "denim", dutyTrousers = "denim", bottom = "denim", overShorts = "denim",
    jacket = "suit", openCoat = "coat", coat = "coat",
    topStreetBiker = "leather", topStreetLace = "fine", topStreetRace = "tight", topStreetHood = "knit",
    topStreetFrill = "fine", topStreetCollege = "shirt", topStreetVinyl = "tight",
    streetShorts = "denim", streetJeans = "denim", streetRipped = "denim", streetLow = "wide",
    dressMandarin = "knit", dressBandeau = "tight",
    male_casualsuit = "shirt", male_elegantsuit = "suit", male_worksuit = "denim",
}

-- Cuts of another cloth than the usual one of their slot. Two numbers stand for all cuts from the first to the second.
local cuts = {
    top = {
        stiff = {{2, 4}, 47, 49, {98, 122}, 133, 134, 197, 213, 216},
        tight = {8, 10, 11, 17, 18, 27, 28, 29, 30, 34, 35, 43, 46, 48, 67, 75, 88, 142, 144, 145, 146, 152,
                 173, 174, 176, 178, 180, 182, 195, 204, 205, 206, 215, 219},
        knit = {41, 55, 57, 58, 76, 89, 131, 158, 160, 162, 168, 169, 208},
        fine = {{14, 16}, 23, 25, {31, 33}, 38, 44, 50, 51, 91, 93, 94, 95, {127, 129}, 135, 136, 138, 140, 141, 147,
                149, 150, 194, 196, 198, 201, 203, 214, 218, 222},
    },
    bottom = {
        stiff = {52, 110},
        tight = {5, 6, 7, 45, 133, 135, 138, 140},
        slim = {27, 47, 62, 68, 77, 78, 114, 128, 151, 171},
        leather = {53, 57, 65, 87, 90, 112, 143, 145},
        suit = {30, 31, 44, 58, 67, {71, 76}, 91, {97, 101}, {103, 105}, 107, 109, 125, 129},
        wide = {{9, 12}, 15, {21, 24}, 29, {32, 35}, 38, 46, 50, 55, 56, 60, 63, 81, 84, 94, 95, 106, 108, 111, 116,
                118, 120, 126, 127, 131, 137, 150, 152, 160, {164, 170}, 172},
    },
    openCoat = {
        stiff = {39},
        leather = {3, 24, {40, 49}, 52, {67, 78}, 105, {125, 129}, 145, 163, 164, 166, 168, 203, 209, 225},
        shirt = {8, 31, 61, 83, 120, 157, 171, 183, 210, 214},
        knit = {26, 34, 87, 178, 192},
        suit = {25, 30, 35, {54, 60}, {62, 66}, 109, 110, {135, 140}, {146, 150}, 152, 154, 156, {158, 161}, 202, 211,
                222, 224},
    },
    dress = {stiff = {17, 41, 73}, knit = {10, 62, 81, 84}},
    costume = {stiff = {{17, 19}}, leather = {26, 30, 33}, tight = {34}},
}

local exceptions = {}
for slot, families in pairs(cuts) do
    for style, list in pairs(families) do
        for _, entry in ipairs(list) do
            local first, last = entry, entry
            if type(entry) == "table" then first, last = unpack(entry) end
            for cut = first, last do
                assert(not exceptions[slot .. cut], slot .. cut)
                exceptions[slot .. cut] = style
            end
        end
    end
end

-- Return depth and width in metres, or nothing for a part that keeps its shape. Parts carry the names of their meshes.
return function(name)
    local style = styles[exceptions[name] or usual[name:match("^(.-)%d*$")]]
    if style then return style[1] / 1000, style[2] / 1000 end
end
