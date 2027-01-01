local Backstage = require("games.linden.character.backstage")
local Nightlife = {}
local rigs = {}

-- These are saved dress indices. Other collections own the intervening cuts.
Nightlife.names = {
    [25] = "Konzert-Shirtkleid",
    [38] = "Zipper-Mini",
    [39] = "Kettenrückenrobe",
    [40] = "Orbit-Cutout",
    [41] = "Korsett-Etui",
    [42] = "Wasserfallkleid",
    [43] = "Tresenfrack",
    [44] = "Nietengurt-Mini",
    [45] = "Fransenkleid",
    [46] = "Schlitzrobe",
    [47] = "Prisma-Bühnenkleid",
}

-- Visible front opening below the shoulder in metres. Zero keeps a closed chest panel.
Nightlife.openings = {
    [25] = 0, [38] = 0.072, [39] = 0.128, [40] = 0, [41] = 0.107,
    [42] = 0.139, [43] = 0.139, [44] = 0.088, [45] = 0.108, [46] = 0.146, [47] = 0,
}

-- Only the dress and upper skin belong to this library. Legs and shorts stay shared.
function Nightlife.rig(body, cut)
    if not Nightlife.names[cut] or (body ~= "male" and body ~= "female") then return nil end
    rigs[body] = rigs[body] or Backstage.open("assets/characters/nightlife-" .. body .. ".glb")
    return rigs[body]
end

return Nightlife
