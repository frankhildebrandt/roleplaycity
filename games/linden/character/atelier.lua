-- Underwear with volume of its own. Loose trim is a separate mesh and stays off below other clothing.
local function set(list)
    local result = {}
    for _, cut in ipairs(list) do result[cut] = true end
    return result
end

return {
    bras = {
        [103] = "Volant-Bandeau",
        [104] = "Schößchen-Bustier",
        [105] = "Fransen-Neckholder",
        [106] = "Flügel-Bralette",
        [107] = "Riemen-Bandeau",
        [108] = "Schnür-Bustier",
        [109] = "Rüschenhemd",
        [110] = "Einträger mit Volant",
        [111] = "Stehkragen-Top",
        [112] = "Schleifen-Bandeau",
    },
    briefs = {
        [123] = "French Knickers",
        [124] = "Pumphose",
        [125] = "Rüschenslip",
        [126] = "Röckchenslip",
        [127] = "Schleifenslip",
        [128] = "Schnürslip",
        [129] = "Fransenslip",
        [130] = "Herzslip",
        [131] = "Volantslip",
        [132] = "Zweierlei-Slip",
    },
    trims = {
        bra = set({103, 104, 105, 106, 109, 110, 112}),
        briefs = set({123, 124, 125, 126, 127, 129, 131}),
    },
}
