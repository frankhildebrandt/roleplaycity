local Backstage = require("games.linden.character.backstage")
local Costumes = require("games.linden.character.costumes")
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

-- Formal gloves share the same three lengths in each fabric, matching armwear/gala.py.
Armwear.gloves = {}
local fabrics = {{"Satin", Fabrics.finish.satin}, {"Spitze", Fabrics.finish.lace}, {"Samt", Fabrics.finish.velvet}}
local hems = {{"Kurz", 1.73}, {"Ellbogen", 1.105}, {"Oper", 0.43}}
for _, fabric in ipairs(fabrics) do
    for _, hem in ipairs(hems) do
        local cut = #Armwear.names + 1
        Armwear.names[cut] = fabric[1] .. " · " .. hem[1]
        Armwear.gloves[cut] = {pack = "gala", finish = fabric[2], hem = hem[2], clearance = 2}
    end
end
Armwear.names[32] = "Flutgriff · Waschhandschuh"
Armwear.gloves[32] = {pack = "wash", finish = 0, hem = 1.325, clearance = 3}
Armwear.names[33] = "Fischhaut · Nassgriff"
Armwear.names[34] = "Rundenpause · Boxhandschuh"
Armwear.gloves[33] = {pack = "faustwerk", finish = 0, hem = 1.435, clearance = 3, storm = true}
Armwear.gloves[34] = {pack = "faustwerk", finish = Fabrics.finish.satin, hem = 1.62, clearance = 3, mitten = "box"}

-- Each Kaizeug cuff has its own articulated hand in both lengths.
local function kaizeug(id, name, hand, hem, clearance, finish)
    Armwear.names[id] = name
    Armwear.gloves[id] = {pack = "kaizeug", hand = hand, hem = hem, clearance = clearance, finish = finish or 0}
end
kaizeug(35, "Kurvenfahrt · Autohandschuh", "driver", 1.768, 3)
kaizeug(36, "Tafelglanz · Galahandschuh", "valet", 1.658, 2, Fabrics.finish.satin)
kaizeug(37, "Zugring · Punkstulpe", "punk", 1.49, 3)
kaizeug(38, "Bordstein · Handschoner", "guard", 1.41, 3)
kaizeug(39, "Schraubstock · Montagehandschuh", "workshop", 1.597, 3)
kaizeug(40, "Druckprobe · Tauchhandschuh", "diver", 1.32, 3)
require("games.linden.character.accessories.klint.labels")(Armwear.names, "armwear")
local finishes = {
    [43] = Fabrics.finish.satin, [44] = Fabrics.finish.lace, [45] = Fabrics.finish.velvet,
    [59] = Fabrics.finish.satin, [61] = Fabrics.finish.lace, [62] = Fabrics.finish.lace,
}

local function active(look)
    return not look.duty and not look.studio and look.armwear ~= 1 and Armwear.names[look.armwear] ~= nil
end

local function selected(look, sign)
    return (look.armSide or 1) == 1 or look.armSide == (sign < 0 and 2 or 3)
end

-- Only the padded mitten holds a fist. The opposite hand and fingerless ends keep gesturing.
function Armwear.boxing(look, sign)
    local glove = Armwear.gloves[look.armwear]
    return glove ~= nil and glove.mitten ~= nil and look.armEnd == 3 and active(look) and selected(look, sign)
        and not Costumes.mascot(look)
end

-- Keep the gown in the fitting mirror if every selected glove clears its sleeves and tuck zone.
function Armwear.showsDress(look)
    local cut = Armwear.gloves[look.armwear]
    if not cut or (look.dress or 1) == 1 then return false end
    for sign = -1, 1, 2 do
        if selected(look, sign) and length(look, sign) + 0.15 > cut.hem then return false end
    end
    return true
end

-- Layers owns the original pair until an arm covering supplies at least one hand.
function Armwear.replaces(look)
    return active(look) and (look.armEnd == 2 or look.armEnd == 3)
end

-- Match the thinner formal shell in millimetres. A classic glove may remain on the opposite side.
function Armwear.clearance(look, sign)
    if Armwear.replaces(look) and selected(look, sign) then
        local glove = Armwear.gloves[look.armwear]
        return glove and glove.clearance or 3
    end
    return (look.gloves or 1) > 1 and 3 or 0
end

function Armwear.covered(look, sign)
    return Armwear.clearance(look, sign) > 0
end

local function library(pack)
    rigs[pack] = rigs[pack] or Backstage.open("assets/characters/armwear-" .. pack .. ".glb")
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

-- Tuck only the arm under a sleeve. Match the wrist finish to the selected glove on that side.
function Armwear.fit(look, add, parts, targets)
    if not active(look) then return end
    local body = bodies[look.body]
    local glove = Armwear.gloves[look.armwear]
    local pack = glove and glove.pack .. "-" .. body or look.armwear >= 41 and "klint-" .. body
        or look.armwear >= 18 and "quarter-" .. body or body
    local dye = Fabrics.palette[look.armColor or 1]
    local pattern = (glove and glove.finish or finishes[look.armwear] or 0) + (look.armPrint or 1)
    local shape = look.build .. look.fitness
    local replace = Armwear.replaces(look)
    for sign = -1, 1, 2 do
        local side = sign < 0 and "L" or "R"
        if selected(look, sign) then
            local cuff = length(look, sign)
            -- Roll the storm cuff over the end of long oilskin sleeves.
            if glove and glove.storm and cuff >= 1.70 and cuff < 1.90 then cuff = 1.62 end
            if cuff < 1.70 then
                local previous = targets.outerSleeve
                targets.outerSleeve = cuff
                local name = "armwear" .. look.armwear .. side
                add(name, Fabrics.texture, 15, dye, shape .. ":" .. cuff, library(pack)).variant = pattern
                targets.outerSleeve = previous
            end
            if replace then
                local prefix = glove and (glove.hand or glove.pack) or "arm"
                if glove and glove.mitten and look.armEnd == 3 then
                    prefix = glove.mitten
                    parts.mittens = parts.mittens or {}
                    parts.mittens[sign < 0 and "left" or "right"] = #parts + 1
                end
                local name = prefix .. (look.armEnd == 2 and "Open" or "Glove") .. side
                add(name, Fabrics.texture, 15, dye, shape, library(glove and pack or body)).variant = pattern
            end
        elseif replace then
            classic(look, add, "armGlove" .. side, parts[1].texture, shape, body)
        end
    end
end

return Armwear
