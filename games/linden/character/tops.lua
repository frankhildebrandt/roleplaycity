local Torso = require("games.linden.character.torso")
local Fabrics = require("games.linden.character.fabrics")
local Underwear = require("games.linden.character.underwear")
local Pieces = require("games.linden.character.separates")
local Tailoring = require("games.linden.character.tailoring")
local Tops = {}
local bodies = {"male", "female"}
local meshes = setmetatable({}, {__mode = "v"})

-- Both adult rigs use the same saved numbers. Slot one keeps the original outfit.
Tops.names = {
    "Ohne Top", "Schnürkorsage", "Miederkorsage", "Goth-Korsage",
    "Matrosen-Crop", "Wickel-Crop", "One-Shoulder-Crop", "Bandeau",
    "Loop-Top", "Muskelshirt", "Racerback", "Fischerhemd",
    "Kapuzenweste", "Puffärmelbluse", "Schößchentop", "Glockenärmel",
    "Trikot", "Laufshirt", "Trainingsjacke",
    "V-Ausschnitt-Shirt", "U-Ausschnitt-Shirt", "Herzausschnitt-Top",
    "Wickelbluse", "Offenes Hemd", "Reversbluse",
    "Arbeitsshirt", "Hoher Neckholder", "V-Neckholder", "Wickel-Neckholder", "Neckholder-Crop",
    "Schluppenbluse", "Carmenbluse", "Stehkragenbluse", "Diagonaltop", "Ringershirt",
    "Baseballshirt", "Fransen-Crop", "Spitzenbluse", "Poloshirt", "Henley",
    "Häkel-Top", "Bonbon-Kurzshirt",
    "Kettenrücken-Top", "Wasserfalltop", "Smokingtop", "Ring-Neckholder",
    "Spitzkorsage", "Gurt-Top", "Tresenmieder", "Knotenbluse",
    "Netz-Top", "Riss-Top", "Konzertshirt", "Cape-Top",
    "Stauergarn · Schulterpulli", "Ölspur · Monteurhemd", "Störlaut · Nadelshirt", "Restfaden · Flickpulli",
    "Umweg · Zipshirt", "Sielkrähen · Boxshirt", "Roulette · Biesenhemd", "Lichtregen · Paillettentop",
    "Ofenpost · Bowlinghemd", "Zackenstich · Westernhemd",
    "Frühgebot · Fischerkittel", "Mittelwelle · Retrohemd", "Lee · Rashguard",
}

-- Metres from the shoulder down to the end of each low neckline.
Tops.openings = {
    [2] = 0.081, [3] = 0.061, [6] = 0.072, [8] = 0.078, [10] = 0.078,
    [21] = 0.106, [22] = 0.112, [23] = 0.090, [24] = 0.122, [25] = 0.110,
    [28] = 0.124, [29] = 0.073, [34] = 0.0604, [37] = 0.069,
    [38] = 0.082, [39] = 0.078, [41] = 0.074,
    [44] = 0.109, [45] = 0.129, [46] = 0.063, [47] = 0.103, [49] = 0.085, [50] = 0.106,
    [56] = 0.075, [57] = 0.055, [61] = 0.115, [62] = 0.097, [63] = 0.100, [64] = 0.0835,
    [66] = 0.094,
}

-- The work shirt shares its rig with the workwear bib. Load each other collection on first use.
local function library(body, cut)
    if cut == 26 then return Tailoring.rig(body) end
    if cut >= 65 then return Tailoring.rig(body, "tops-revier") end
    if cut >= 63 then return Tailoring.rig(body, "tops-trade") end
    local family = cut >= 55 and "tops-shift" or cut >= 43 and "tops-night" or cut >= 27 and "tops-mode" or "tops"
    return Tailoring.rig(body, family)
end

-- Only cuts with exposed midriffs need the matching waistband of the original trousers.
local function trimName(look)
    local cut = look.top
    local name = "topTrim" .. cut
    if Pieces.midriff(cut) then
        local waist = Underwear.waist(look)
        if waist ~= "waist" then return name .. "_" .. waist end
    end
    return name
end

-- The matching trim carries the exposed arms, neck and waist on the tattooed layer map.
function Tops.fit(look, add, parts, targets, animated, lowerSkin)
    local body, cut = bodies[look.body], look.top
    if cut == 1 or not Tops.names[cut] then return end
    local rig = library(look.body, cut)
    local shape = look.build .. look.fitness
    targets.opening = Tops.openings[cut]
    local cloth = add("top" .. cut, Fabrics.texture, 15, Fabrics.palette[look.topColor or 1], shape, rig)
    cloth.variant = Tailoring.print(look, "top")
    local name = trimName(look)
    local key = Torso.key(body, name, shape, targets)
    local mesh = meshes[key] or rig:part(name, targets, animated)
    meshes[key] = mesh
    parts[#parts + 1] = {
        mesh = mesh, texture = lowerSkin(), kind = 1, color = parts[1].color, variant = 0, transparent = false,
    }
end

return Tops
