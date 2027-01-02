local Figure = require("games.linden.character.figure")
local BodyHair = require("games.linden.character.body_hair")

-- Cups follow each side, so their neckline never ends. The third fold step is the natural one.
local Torso = {
    steps = 9, neutral = 4, contours = 5, folds = 5, natural = 3, cups = 1,
    sides = {"bustL", "bustR", "liftL", "liftR"},
    spacious = {"bustGap"},
}

-- Old integer selections stay at the same physical position between finer stops.
Torso.scale = {}
Torso.legacy = {chest = 7, bust = 7}

-- Every feature has a number of steps and a neutral one.
Torso.fields = {
    {"chest", Torso.steps, Torso.neutral}, {"bust", Torso.steps, Torso.neutral}, {"neckline", Torso.contours, 1},
}
for _, key in ipairs(Torso.sides) do Torso.fields[#Torso.fields + 1] = {key, 5, 3} end
Torso.fields[#Torso.fields + 1] = {"cleavage", Torso.folds, Torso.natural}
Torso.fields[#Torso.fields + 1] = {"bustGap", 5, 3}

for _, field in ipairs(Torso.fields) do Torso.scale[field[1]] = 16 end

for _, key in ipairs(Figure.fields) do
    Torso.fields[#Torso.fields + 1] = {key, Figure.steps, Figure.neutral}
end

-- Bra shaping presets: {lift, push, gather, cleavage}.
local braLifts = {
    [2] = {0, 0, 0, 0},
    [3] = {0.08, -0.45, -0.08, -0.25},
    [4] = {0.32, 0.06, 0.05, 0.08},
    [5] = {0.68, 0.14, 0.12, 0.18},
    [6] = {0.82, 0.38, 0.32, 0.38},
    [7] = {0.92, 0.56, 0.68, 0.62},
    [8] = {1.00, 0.78, 1.50, 0.88},
}
local braGathers = {
    [2] = {-0.40, -0.20},
    [3] = {0.32, 0.20},
    [4] = {0.68, 0.45},
    [5] = {1.00, 0.70},
    [6] = {1.50, 0.88},
    [7] = {2.00, 1.00},
}
-- Tailored corset lacing presets: {lift, push, gather, cleavage}.
-- Existing shipped corset models keep their neutral contour on Standard until tailored.
local corsetFits = {
    [2] = {0, 0, 0, 0},
    [3] = {0.38, 0.10, 0.25, 0.20},
    [4] = {0.72, 0.28, 0.65, 0.45},
    [5] = {0.88, 0.48, 1.15, 0.70},
    [6] = {0.96, 0.64, 1.58, 0.88},
    [7] = {1.00, 0.80, 2.00, 1.00},
}
local corsetTops = {[2] = true, [3] = true, [4] = true, [47] = true, [49] = true,
                    [133] = true, [134] = true, [197] = true, [213] = true, [216] = true}
for cut = 98, 122 do corsetTops[cut] = true end

function Torso.corsetTop(cut)
    return corsetTops[cut] == true
end
local cutStyles = {
    sport = {0.12, -0.22, 0, -0.10},
    balconette = {0.48, 0.10, 0.12, 0.12},
    plunge = {0.28, 0.08, 0.42, 0.28},
    support = {0.26, 0.06, 0.15, 0.12},
    soft = {0.08, 0, 0, 0},
}
local braCutCache = {}

local function braDefault(cut)
    local style = braCutCache[cut]
    if style then return style end
    local name = require("games.linden.character.underwear").bras[cut] or ""
    if name:find("Sport") or name:find("Racerback") or name:find("Wabentop") or name:find("Blitz")
        or name:find("Regatta") or name:find("Einträger") or name:find("Zielflaggen") then
        style = cutStyles.sport
    elseif name:find("Balconette") then
        style = cutStyles.balconette
    elseif name:find("Plunge") or name:find("Klebe") or name:find("Schlüsselloch") or name:find("Kreuz") then
        style = cutStyles.plunge
    elseif name:find("Bügel") or name:find("Longline") or name:find("Herz") or name:find("Wickel")
        or name:find("Neckholder") then
        style = cutStyles.support
    else
        style = cutStyles.soft
    end
    braCutCache[cut] = style
    return style
end

-- Return effective lift, volume push, inward gather and cleavage boost from a worn bra and/or corset.
function Torso.braShape(look)
    if look.studio or look.duty or (look.swim or 1) > 1 or (look.costume or 1) > 1 or (look.swimTop or 1) > 1 then
        return
    end
    local lift, push, gather, cleavage
    local bra = look.bra or 1
    if bra > 1 and bra ~= 17 then
        local base = braDefault(bra)
        local liftPreset = braLifts[look.braLift or 1]
        local gatherPreset = braGathers[look.braGather or 1]
        lift = liftPreset and liftPreset[1] or base[1]
        push = liftPreset and liftPreset[2] or base[2]
        gather = gatherPreset and gatherPreset[1] or (liftPreset and liftPreset[3] or base[3])
        cleavage = gatherPreset and gatherPreset[2] or (liftPreset and liftPreset[4] or base[4])
        if gatherPreset and liftPreset then
            cleavage = math.min(1, math.max(-1, cleavage + 0.35 * liftPreset[4]))
        end
    end
    local corset = (look.dress or 1) <= 1 and corsetTops[look.top] and corsetFits[look.corsetFit or 1] or nil
    if corset then
        if not lift then
            if (look.corsetFit or 1) ~= 2 then
                lift, push, gather, cleavage = corset[1], corset[2], corset[3], corset[4]
            end
        elseif (look.corsetFit or 1) ~= 2 then
            lift = math.max(lift, corset[1])
            push = math.max(push, corset[2])
            gather = math.max(gather, corset[3])
            cleavage = math.max(cleavage, corset[4])
        end
    end
    return lift, push, gather, cleavage
end

local function clamp(value, lo, hi)
    return math.max(lo, math.min(hi, value))
end

-- Apply the same body-space transformation to each newly built part, before animation.
function Torso.bind(targets, look)
    local chosen = {}
    for i, field in ipairs(Torso.fields) do
        local key, steps, neutral = unpack(field)
        local value = look[key] or neutral
        targets[key], chosen[i] = (value - neutral) / ((Torso.legacy[key] or steps) - neutral), value
    end
    targets.gather = -targets.bustGap
    local lift, push, gather, cleavage = Torso.braShape(look)
    if lift then
        targets.neckline = clamp(targets.neckline + lift, 0, 1)
        targets.bust = clamp(targets.bust + push, -1, 5 / 3)
        targets.gather = clamp(targets.gather + gather, -1, 2)
        targets.cleavage = clamp(targets.cleavage + cleavage, -1, 1)
        chosen[#chosen + 1] = ("b%.2f,%.2f,%.2f,%.2f"):format(lift, push, gather, cleavage)
    end
    if look.body == 2 then
        local large = clamp(targets.bust, 0, 1)
        targets.bustSmall = clamp(-targets.bust, 0, 1)
        targets.bustLarge = large
        targets.bustFull = clamp((targets.bust - 1) * 1.5, 0, 1)
        targets.bustLift = (0.4 + 0.6 * large) * targets.neckline
    end
    targets.body, targets.fitKey = look.body, table.concat(chosen, ",")
    -- Hair and bandages need the triangles of skin and cloth. Meshes that keep them are cached separately.
    targets.hairy = BodyHair.any(look) or look.dressed == true
    if targets.hairy then targets.fitKey = targets.fitKey .. ":hairy" end
end

function Torso.key(body, name, shape, targets)
    local key = table.concat({body, name, shape or "", targets.fitKey or "", targets.opening or "", targets.headKey or ""}, ":")
    -- Skin and cloth below a harness are gathered to its shape.
    if targets.gathered then key = key .. ":harness" .. targets.gathered end
    if targets.sculpted then key = key .. ":sculpted" end
    if targets.silhouette then key = key .. ":bed" end
    return targets.picking and "studio:" .. key or key
end

return Torso
