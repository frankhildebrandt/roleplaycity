local Torso = require("games.linden.character.torso")
local Fabrics = require("games.linden.character.fabrics")
local Underwear = require("games.linden.character.underwear")
local Pieces = require("games.linden.character.separates")
local Tailoring = require("games.linden.character.tailoring")
local Coats = require("games.linden.character.coats")
local Corvane = require("games.linden.character.corvane")
local Tops = {}
Tops.procedural = CropWorkshop ~= nil and os.getenv("RPC_CROP_PILOT") ~= "0"
local patterns = Tops.procedural and require("games.linden.character.corvane.patterns") or {}
local workshop = Tops.procedural and CropWorkshop.new()
local pending = setmetatable({}, {__mode = "v"})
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
    "Stadtlinie · Diensthemd", "Wachbuch · Funkhemd", "Pflegegang · Kasack", "Sperrfeld · Warnpolo",
    "Zündfolge · Boxenhemd", "Nietbank · Schlosserhemd", "Kreidestrich · Kittelhemd", "Anriss · Muskelshirt",
    "Takelzug · Rollkragen", "Fährwacht · Kieler Hemd", "Stückgut · Stauerkittel", "Pegelstrich · Deckshirt",
    "Zapfhahn · Riegelhemd", "Eiswürfel · Fliegenhemd", "Absacker · Kubakragen", "Bitterglas · Wickelhemd",
    "Kontobuch · Krawattenhemd", "Vollmacht · Haifischkragen", "Buchbinder · Oxfordhemd", "Stammgast · Klubkragen",
    "Kabelbrand · Riemenshirt", "Sägezahn · Risspulli", "Nadelzug · Kettenhemd",
    "Schlussakt · Rüschenhemd", "Rampe · Fanfarenhemd", "Spiegelball · Discohemd", "Fadenspiel · Drapiershirt",
    "Kellerlicht · Netztrikot", "Sommerdeck · Frotteepolo", "Nebelschnitt · Clubshirt",
    "Karree-Korsage", "Bandeau-Korsage", "Knopfkorsage", "V-Korsage", "Korsage mit Rückenschnürung",
    "Schleifenkorsage", "Korsage mit Schnürlatz", "Rosettenkorsage", "Bogenmieder", "Puffärmelkorsage",
    "Fächerkorsage", "Schärpenkorsage", "Korsage mit Kettchen", "Kreuzmieder", "Broschenkorsage",
    "Kurzes Ringmieder", "Kurzes Knopfmieder", "Kurzes Fächermieder", "Kurzes Diagonalmieder", "Kurzes Neckholdermieder",
    "Zweireihige Langkorsage", "Langmieder mit Spitzenbesatz", "Doppelschnürkorsage", "Langkorsage mit Haken", "Schößchenkorsage",
    [223] = "Nachtfahrt · Ledertop",
    [224] = "Goldöse · Schnürtop",
    [225] = "Zündfunke · Bandeau mit Ärmeln",
    [226] = "Rotfuchs · Kapuzenjacke",
    [227] = "Picknick · Rüschentop",
    [228] = "Kolleg · Bluse mit Pullunder",
    [229] = "Vinyl · Ripp-Rollkragen",
    [280] = "Glutherz · Ripp-Trägertop",
}

local klint = {
    "business", "evening", "club", "street", "daily",
    "sport", "work", "retro", "summer", "avantgarde",
}
for _, item in ipairs(require("games.linden.character.klint.tops")) do
    Tops.names[item[3].top] = item[1]
end

local street = {[223] = "Biker", [224] = "Lace", [225] = "Race", [226] = "Hood", [227] = "Frill",
                [228] = "College", [229] = "Vinyl", [280] = "Rib"}

-- Knits whose ribs run around the wearer and therefore need the body form in the shader.
local finishes = {[229] = 46, [280] = 51}

-- Metres from the shoulder down to the end of each low neckline.
Tops.openings = {
    [2] = 0.081, [3] = 0.061, [6] = 0.072, [8] = 0.078, [10] = 0.078,
    [21] = 0.106, [22] = 0.112, [23] = 0.090, [24] = 0.122, [25] = 0.110,
    [28] = 0.124, [29] = 0.073, [34] = 0.0604, [37] = 0.069,
    [38] = 0.082, [39] = 0.078, [41] = 0.074,
    [44] = 0.109, [45] = 0.129, [46] = 0.063, [47] = 0.103, [49] = 0.085, [50] = 0.106,
    [56] = 0.075, [57] = 0.055, [61] = 0.115, [62] = 0.097, [63] = 0.100, [64] = 0.0835,
    [66] = 0.094,
    [70] = 0.076, [71] = 0.070, [74] = 0.089, [77] = 0.110, [78] = 0.0875,
    [82] = 0.103, [83] = 0.083, [89] = 0.064, [90] = 0.109, [93] = 0.118, [96] = 0.115,
    [98] = 0.067, [99] = 0.073, [100] = 0.090, [101] = 0.083, [102] = 0.075,
    [103] = 0.092, [104] = 0.075, [105] = 0.084, [106] = 0.084, [107] = 0.065,
    [108] = 0.096, [110] = 0.116, [113] = 0.081, [114] = 0.073, [115] = 0.078,
    [118] = 0.080, [119] = 0.095, [120] = 0.081, [121] = 0.108, [122] = 0.088,
    [129] = 0.083, [130] = 0.1064, [133] = 0.0751, [134] = 0.0622, [135] = 0.0854,
    [136] = 0.0761, [137] = 0.1142, [141] = 0.0728, [142] = 0.0644, [148] = 0.0866,
    [149] = 0.1158, [165] = 0.0939, [166] = 0.0794, [171] = 0.120, [173] = 0.0646,
    [181] = 0.072, [182] = 0.0708, [188] = 0.0728, [189] = 0.0701, [191] = 0.0965,
    [192] = 0.0977, [195] = 0.103, [197] = 0.0764, [198] = 0.0989, [199] = 0.0851,
    [200] = 0.0709, [201] = 0.102, [203] = 0.0698, [204] = 0.0852, [206] = 0.1076,
    [208] = 0.0724, [210] = 0.0781, [211] = 0.103, [212] = 0.0872, [216] = 0.0849,
    [218] = 0.0898, [220] = 0.0809,
    [223] = 0.075, [224] = 0.1525, [225] = 0.096, [226] = 0.128, [227] = 0.205, [228] = 0.076,
    [280] = Torso.cups,
}

-- Tight cloth spans the breastbone instead of sticking to it. Metres from the shoulder to its free front edge.
Tops.taut = {[280] = 0.048}

Corvane.extend("top", "name", Tops.names)
Corvane.extend("top", "opening", Tops.openings)

local tails = {[68] = true, [69] = true, [80] = true, [81] = true, [84] = true,
               [85] = true, [86] = true, [87] = true, [91] = true, [93] = true}

-- Only Hansekontor shirt tails can be let out over a full-length legacy undershirt.
function Tops.tucked(look)
    local vest = look.vest or 1
    return tails[look.top] and (vest == 1 or vest >= 13) or false
end

-- The thin turtleneck leaves no slack inside a waistband. Trousers, skirts and belts move in with it.
function Tops.snug(look)
    return look.top == 229 and (look.vest or 1) == 1
end

-- Classic shirts, loose tops and vests hang over the waistband. Crop tops, tucked tails and the fitted
-- turtleneck leave it visible.
function Tops.overWaist(look)
    local top = look.top or 1
    if Tops.tucked(look) or Tops.snug(look) then return false end
    if top == 1 and (look.outfit or 8) ~= 8 then return true end
    return (look.vest or 1) > 1 or top ~= 66 and top ~= 67 and not Pieces.midriff(top)
end

-- The work shirt shares its rig with the workwear bib. Load each other collection on first use.
local function library(body, cut)
    if cut == 280 then return Tailoring.rig(body, "street-hearts") end
    if cut == 228 or cut == 229 then return Tailoring.rig(body, "street-college") end
    if street[cut] then return Tailoring.rig(body, "street-tops") end
    if cut == 26 then return Tailoring.rig(body) end
    if Corvane.cuts.top[cut] then return Tailoring.rig(body, Corvane.cuts.top[cut].pack) end
    if cut >= 123 then return Tailoring.rig(body, "tops-klint-" .. klint[1 + math.floor((cut - 123) / 10)]) end
    if cut >= 98 then return Tailoring.rig(body, "tops-corsets") end
    if cut >= 68 then return Tailoring.rig(body, "tops-hansekontor") end
    if cut >= 65 then return Tailoring.rig(body, "tops-revier") end
    if cut >= 63 then return Tailoring.rig(body, "tops-trade") end
    local family = cut >= 55 and "tops-shift" or cut >= 43 and "tops-night" or cut >= 27 and "tops-mode" or "tops"
    return Tailoring.rig(body, family)
end

-- Only cuts with exposed midriffs need the matching waistband of the original trousers.
local function trimName(look)
    local cut = look.top
    if street[cut] then return "topTrimStreet" .. street[cut] end
    local name = "topTrim" .. cut
    if Pieces.midriff(cut) then
        local waist = Underwear.waist(look)
        if waist ~= "waist" then return name .. "_" .. waist end
    end
    return name
end

-- Share work across nearby people wearing the same cut. A different waistband only needs another trim.
local function request(pattern, body, name, priority)
    local key = body .. ":" .. name .. ":" .. pattern.key
    local job = pending[key] or workshop:request(pattern, body, name, priority)
    pending[key] = job
    return job
end

function Tops.prepare(look, priority)
    local pattern = patterns[look.top]
    if not pattern then return end
    local jobs = {}
    local function queue(name) jobs[name] = request(pattern, look.body, name, priority) end
    queue("top" .. look.top)
    if Corvane.cups(look.top) then queue("topCups" .. look.top) end
    queue(trimName(look))
    return jobs
end

-- Jobs at work and waiting, then the pieces and bytes in the cache of the workshop.
function Tops.sewing()
    if not workshop then return 0, 0, 0, 0 end
    return workshop:load()
end

-- Keep the workshop closure out of Tops.fit so LuaJIT can trace the regular fitting loop.
local function sewnRig(look, pattern, base)
    return {part = function(_, name, weights, channels)
        local job = look.cropJobs and look.cropJobs[name] or request(pattern, look.body, name, true)
        return base:sew(name, weights, channels, job)
    end}
end

-- The matching trim carries the exposed arms, neck and waist on the tattooed layer map.
-- Under a sleeveless coat it moves with the cloth, which keeps the bare arm inside a short sleeve.
-- Under a sleeved one only the trunk gives way together with the cloth.
-- Inside trousers it stays behind the waistband that a loose top presses flat.
-- Without trousers or a skirt it rolls in together with the briefs.
function Tops.fit(look, add, parts, targets, animated, lowerSkin, base, briefs)
    local body, cut = bodies[look.body], look.top
    if cut == 1 or not Tops.names[cut] then return end
    local pattern = patterns[cut]
    local shape = look.build .. look.fitness
    local rig
    if pattern and base and base.sew then
        shape = shape .. ":" .. pattern.key
        rig = sewnRig(look, pattern, base)
    else
        rig = library(look.body, cut)
    end
    local previous = targets.underShirt
    if tails[cut] and not Tops.tucked(look) then
        targets.underShirt, shape = 1, shape .. "loose"
    end
    targets.opening = Tops.openings[cut]
    targets.taut = Tops.taut[cut]
    targets.sculpted = look.body == 2 and 1 or nil
    local panel = street[cut] and "topStreet" .. street[cut] or "top" .. cut
    local cloth = add(panel, Fabrics.texture, 15, Fabrics.palette[look.topColor or 1], shape, rig)
    cloth.variant = Tailoring.print(look, "top")
    if street[cut] and (look.topMotif or 1) == 1 then
        local style = finishes[cut] or 33 + cut - 223
        cloth.variant = Fabrics.style(look.topPrint, style) + (finishes[cut] and (look.body - 1)*32768 or 0)
    end
    targets.taut = nil
    parts.worn.top = cloth
    if Corvane.cups(cut) then
        add("topCups" .. cut, Fabrics.texture, 15, Fabrics.palette[look.topColor or 1], shape, rig).variant = cloth.variant
    end
    if cut == 224 then
        add("streetLaceEyelets", Fabrics.texture, 15, 0xf3bd59, shape, rig).variant = 1
    end
    local name = trimName(look)
    local key = Torso.key(body, name, shape, targets)
    local outer, back = targets.outerSleeve, targets.backEase
    local sleeve = Coats.sleeve(look) or 0
    if sleeve < 0 then
        key, targets.outerSleeve, targets.backEase = key .. ":coat", -1, 1
    elseif sleeve > 0 then
        key, targets.outerSleeve = key .. ":jacket", 1
    end
    if Tops.overWaist(look) and ((look.bottom or 1) > 1 or (look.shorts or 1) > 1) then
        key, targets.overWaist = key .. ":flat", true
    end
    if briefs and Underwear.rolls(look, cloth) then key, targets.rolledWaist = key .. ":rolled", true end
    local mesh = meshes[key] or rig:part(name, targets, animated)
    meshes[key] = mesh
    targets.sculpted = nil
    targets.underShirt, targets.outerSleeve, targets.backEase = previous, outer, back
    targets.rolledWaist, targets.overWaist = nil, nil
    parts.trim = {
        mesh = mesh, texture = lowerSkin(), kind = 1, color = parts[1].color, variant = 0, transparent = false,
    }
    parts[#parts + 1] = parts.trim
end

return Tops
