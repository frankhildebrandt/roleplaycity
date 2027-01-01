local Backstage = require("games.linden.character.backstage")
local Bridal = {}
local rigs = {}

-- Saved dress numbers stay stable when another collection is added.
Bridal.names = {
    [26] = "Braut · Morgenlicht", [27] = "Braut · Standesamt",
    [28] = "Braut · Schwanensee", [29] = "Braut · Seidenfächer",
    [30] = "Braut · Sirene", [31] = "Braut · Flammenkuss",
    [32] = "Braut · Rosengarten", [33] = "Braut · Perlentanz",
    [34] = "Braut · Wolkenschloss", [35] = "Braut · Pfauenrad",
    [36] = "Braut · Konfetti", [37] = "Braut · Mitternacht",
    [48] = "Braut · Kristallbruch", [49] = "Braut · Wirbelsturm",
    [50] = "Braut · Feuerlilie", [51] = "Braut · Sonnenfinsternis",
    [52] = "Braut · Fächerkragen", [53] = "Braut · Blütenmantel",
    [54] = "Braut · Bandgeflecht", [55] = "Braut · Flügelschlag",
}

-- Depths of the open front seams below the shoulder, in metres.
Bridal.openings = {
    [30] = 0.108, [31] = 0.134, [32] = 0.083, [33] = 0.107,
    [37] = 0.057, [48] = 0.090, [49] = 0.057, [50] = 0.087,
    [53] = 0.089, [54] = 0.116, [55] = 0.120,
}

-- Additional shoulder roll in radians leaves room for the first fold below the hip.
function Bridal.clearance(look)
    if not look or not Bridal.names[look.dress] or look.duty or look.studio then return 0 end
    if (look.swim or 1) > 1 or (look.costume or 1) > 1 then return 0 end
    return look.body == 1 and 0.27 or 0.20
end

-- Only the gown and the exposed upper skin belong to this library.
function Bridal.rig(body, cut)
    if not Bridal.names[cut] then return end
    rigs[body] = rigs[body] or Backstage.open("assets/characters/bridal-" .. body .. ".glb")
    return rigs[body]
end

return Bridal
