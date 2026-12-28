local Torso = require("games.linden.character.torso")
local Fabrics = require("games.linden.character.fabrics")
local Coats = {}
local bodies = {"male", "female"}
local rigs = {}
local trims = setmetatable({}, {__mode = "v"})
local hoods = {[4] = true, [9] = true, [10] = true, [13] = true}

-- Saved indices match both adult libraries. The first entry leaves the original jacket in charge.
Coats.names = {
    "Standardjacke",
    "Brandung · Collegejacke", "Nachtfalter · Bikerkutte", "Taktwerk · Crew-Hoodie", "Dachfüchse · Trainingsjacke",
    "Oversize-Bomber", "Baseballjacke", "Skaterhemd", "Steppweste mit Kapuze", "Schlupfanorak",
    "Werkstattjacke", "Warnschutzjacke", "Friesennerz", "Handwerkerlatz", "Anglerweste", "Zunftjacke",
    "Fächerkragen", "Atelierkittel", "Schwalbenschwanz", "Faltencape", "Sternenbolero",
}

-- Called only for long hairstyles. Each rig has its own pivot above the folded hood.
function Coats.collar(look)
    local angle = 0.43
    if hoods[look.coat] then angle = look.body == 1 and 0.75 or 1.05 end
    if look.coat == 20 then angle = look.body == 1 and 0.72 or 1.20 end
    return angle + 0.025 * math.max(0, look.build - 5)
end

-- The jacket includes its underlayer. Only the exposed neck and arms use the tattooed skin map.
function Coats.fit(look, add, parts, targets, animated, lowerSkin)
    local body, cut = bodies[look.body], look.coat
    if cut == 1 or not Coats.names[cut] then return end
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
