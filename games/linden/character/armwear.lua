local Fabrics = require("games.linden.character.fabrics")
local Pieces = require("games.linden.character.separates")
local length = require("games.linden.character.armwear.length")
local Armwear = {}
local bodies = {"male", "female"}
local rigs = {}

-- Saved indices are the same on both adult rigs. The first entry preserves the original outfit.
Armwear.names = {
    "Ohne Armstulpen", "Puls · Sportbund", "Sprint · Kompression", "Ring · Boxbandage",
    "Sattel · Lederstulpe", "Blitz · Schlitze", "Raute · Netz", "Rabe · Schnürung",
    "Kathedrale · Gothic", "Loge · Oper", "Jasmin · Spitze", "Woge · Gerafft",
    "Lilie · Glockensaum", "Wolke · Ballon", "Riegel · Riemen", "Kreuz · Wickelbänder", "Fächer · Volants",
    "Esse · Schweißer", "Stachel · Nieten", "Flicken · Stopfnaht", "Block · Polster", "Portier · Umschlag",
}
Armwear.ends = {"Hand frei", "Fingerlos", "Vollhandschuh"}
Armwear.sides = {"Beide", "Links", "Rechts"}

local function active(look)
    return not look.duty and not look.studio and look.armwear ~= 1 and Armwear.names[look.armwear] ~= nil
end

local function selected(look, sign)
    return (look.armSide or 1) == 1 or look.armSide == (sign < 0 and 2 or 3)
end

-- Layers owns the original pair until an arm covering supplies at least one hand.
function Armwear.replaces(look)
    return active(look) and (look.armEnd == 2 or look.armEnd == 3)
end

-- Ring clearance is per hand, including the classic glove left on the opposite side.
function Armwear.covered(look, sign)
    return (look.gloves or 1) > 1 or Armwear.replaces(look) and selected(look, sign)
end

local function library(pack)
    rigs[pack] = rigs[pack] or Rig.new("assets/characters/armwear-" .. pack .. ".glb")
    return rigs[pack]
end

local function classic(look, add, name, texture, shape, body)
    local color = Pieces.colors.gloves[look.gloves]
    if not color then return end
    local rig = library(body)
    local dye = Fabrics.palette[(look.glovesColor or 1) - 1]
    if dye or (look.glovesPrint or 1) > 1 then
        add(name, Fabrics.texture, 15, dye or color, shape, rig).variant = 8192 + (look.glovesPrint or 1)
    else
        add(name, texture, 14, color, shape, rig).variant = 7 + look.gloves
    end
end

-- Tuck only the arm under a sleeve. Both hands keep the original wrist and finger weights.
function Armwear.fit(look, add, parts, targets)
    if not active(look) then return end
    local body = bodies[look.body]
    local pack = look.armwear >= 18 and "quarter-" .. body or body
    local dye = Fabrics.palette[look.armColor or 1]
    local pattern = look.armPrint or 1
    local shape = look.build .. look.fitness
    local replace = Armwear.replaces(look)
    for sign = -1, 1, 2 do
        local side = sign < 0 and "L" or "R"
        if selected(look, sign) then
            local cuff = length(look, sign)
            if cuff < 1.70 then
                local previous = targets.outerSleeve
                targets.outerSleeve = cuff
                local name = "armwear" .. look.armwear .. side
                add(name, Fabrics.texture, 15, dye, shape .. ":" .. cuff, library(pack)).variant = pattern
                targets.outerSleeve = previous
            end
            if replace then
                local name = (look.armEnd == 2 and "armOpen" or "armGlove") .. side
                add(name, Fabrics.texture, 15, dye, shape, library(body)).variant = pattern
            end
        elseif replace then
            classic(look, add, "armGlove" .. side, parts[1].texture, shape, body)
        end
    end
end

return Armwear
