local Torso = require("games.linden.character.torso")
local Fabrics = require("games.linden.character.fabrics")
local Tailoring = require("games.linden.character.tailoring")
local Coats = {}
local bodies = {"male", "female"}
local rigs = {}
local trims = setmetatable({}, {__mode = "v"})
local hoods = {[4] = true, [9] = true, [10] = true, [13] = true}

-- Saved indices match both adult libraries. The first entry leaves the original jacket in charge.
Coats.names = {
    "Ohne Jacke",
    "Brandung · Collegejacke", "Nachtfalter · Bikerkutte", "Taktwerk · Crew-Hoodie", "Dachfüchse · Trainingsjacke",
    "Oversize-Bomber", "Baseballjacke", "Skaterhemd", "Steppweste mit Kapuze", "Schlupfanorak",
    "Werkstattjacke", "Warnschutzjacke", "Friesennerz", "Handwerkerlatz", "Anglerweste", "Zunftjacke",
    "Fächerkragen", "Atelierkittel", "Schwalbenschwanz", "Faltencape", "Sternenbolero",
    "Arbeitslatz",
}

-- Called only for long hairstyles. Each rig has its own pivot above the folded hood.
function Coats.collar(look)
    local angle = 0.43
    if hoods[look.coat] then angle = look.body == 1 and 0.75 or 1.05 end
    if look.coat == 20 then angle = look.body == 1 and 0.72 or 1.20 end
    return angle + 0.025 * math.max(0, look.build - 5)
end

-- Pullover, anorak, high-neck stage coat and wrap smock cover the whole shirt.
Coats.closed = {[4] = true, [10] = true, [17] = true, [18] = true}

-- Sleeve length along the two arm segments. Vests tuck only the waist.
local sleeves = {[3] = -1, [8] = 1.32, [9] = -1, [14] = 0, [15] = -1, [20] = 0, [22] = 0}
function Coats.sleeve(look)
    if look.duty or look.studio or (look.costume or 1) > 1 then return end
    if Coats.names[look.coat] and look.coat > 1 then
        if not Coats.closed[look.coat] then return sleeves[look.coat] or 1.86 end
    elseif (look.jacket or 1) > 1 then
        return 1.86
    end
end

-- An open front uses the shirt's own skin, neckline and lower edge.
function Coats.fit(look, add, parts, targets, animated, lowerSkin)
    local body, cut = bodies[look.body], look.coat
    if cut == 1 or not Coats.names[cut] then return end
    if not Coats.closed[cut] then return Tailoring.outer(look, add, "coat") end
    rigs[body] = rigs[body] or Rig.new("assets/characters/coats-" .. body .. ".glb")
    local rig, shape = rigs[body], look.build .. look.fitness
    local coat = add("coat" .. cut, Fabrics.texture, 15, Fabrics.palette[look.coatColor], shape, rig)
    coat.variant = look.coatPrint
    local name = "coatTrim" .. cut
    local key = Torso.key(body, name, shape, targets)
    local mesh = trims[key] or rig:part(name, targets, animated)
    trims[key] = mesh
    parts[#parts + 1] = {
        mesh = mesh, texture = lowerSkin(), kind = 1, color = parts[1].color, variant = 0, transparent = false,
    }
end

return Coats
