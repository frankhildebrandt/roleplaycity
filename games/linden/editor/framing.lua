local Stature = require("games.linden.character.stature")
local Armwear = require("games.linden.character.armwear")
local Headwear = require("games.linden.character.accessories.headwear")
local Masks = require("games.linden.character.accessories.mask_layers")
local Corvane = require("games.linden.character.corvane")
local Framing = {}

-- Spans are in metres at the rig's original height. Head and torso anchors follow eye height.
local views = {
    face = {down = 0.040, height = 0.395, width = 0.31},
    gallery = {down = 0.365, height = 1.38, width = 0.95},
    eyes = {down = 0.002, height = 0.105, width = 0.150, yaw = 0},
    lips = {down = 0.066, height = 0.085, width = 0.110, yaw = 0},
    portrait = {down = 0.089, height = 0.54, width = 0.43},
    mask = {down = 0.056, height = 0.47, width = 0.36, yaw = 0.29},
    hair = {down = 0.062, height = 0.69, width = 0.49},
    beard = {down = 0.135, height = 0.54, width = 0.42, yaw = 0.5},
    head = {down = 0.024, height = 0.62, width = 0.45},
    earL = {down = 0.061, height = 0.34, width = 0.29, yaw = -1.32},
    earR = {down = 0.061, height = 0.34, width = 0.29, yaw = 1.32},
    proportions = {down = 0.365, height = 0.91, width = 0.77, yaw = 0},
    torso = {down = 0.40, height = 1.12, width = 0.78},
    neck = {down = 0.25, height = 0.60, width = 0.46},
    arms = {y = 1.14, height = 1.24, width = 0.94, yaw = 0.35},
    mascot = {down = 0.03, height = 1.20, width = 0.92, yaw = 0.35},
    belt = {y = 1.01, height = 0.92, width = 0.90},
    harness = {down = 0.40, height = 0.98, width = 0.78, yaw = 0.35},
    legs = {y = 0.54, height = 1.42, width = 0.72, lift = 0.5},
    hosiery = {y = 0.51, height = 1.47, width = 0.66, lift = 0.5},
    suit = {y = 1.02, height = 1.53, width = 0.86},
    waist = {down = 0.77, height = 0.71, width = 0.69},
    feet = {y = 0.205, height = 0.59, width = 0.61, yaw = 0.66, lift = 0},
    socks = {y = 0.14, height = 0.53, width = 0.59, yaw = 0.60, lift = 0},
    hands = {bone = "hand_l", offset = -0.07, height = 0.36, width = 0.25, yaw = -1.22},
    wristL = {bone = "hand_l", offset = 0.02, height = 0.29, width = 0.22, yaw = -1.23},
    wristR = {bone = "hand_r", offset = 0.02, height = 0.29, width = 0.22, yaw = 1.23},
    ringsL = {bone = "middle_01_l", offset = 0.01, height = 0.24, width = 0.19, yaw = -1.30},
    ringsR = {bone = "middle_01_r", offset = 0.01, height = 0.24, width = 0.19, yaw = 1.30},
}
-- Body hair. The names match the forms of each area.
views.chestHair = {down = 0.44, height = 0.92, width = 0.74, yaw = 0}
views.backHair = {down = 0.44, height = 0.92, width = 0.74, yaw = math.pi}
views.armsHair = {y = 1.28, height = 0.70, width = 0.66, yaw = -1.05}
views.forearmsHair = {y = 1.06, height = 0.62, width = 0.60, yaw = -1.05}
views.legsHair = {y = 0.50, height = 1.24, width = 0.72, yaw = 0.40, lift = 0.5}
views.buttocksHair = {y = 0.90, height = 0.72, width = 0.66, yaw = math.pi}
views.intimateHair = {y = 0.94, height = 0.72, width = 0.66, yaw = 0.25}
views.bodyHair = {y = 0.88, height = 2.05, width = 0.95, yaw = 0.25, lift = 0.5}
views.jacket, views.foundation, views.vest = views.torso, views.torso, views.torso
views.shirt, views.cuff, views.briefs = views.torso, views.hosiery, views.waist
-- Appliques, seen by the wearer.
views.chestL = {down = 0.36, height = 0.62, width = 0.46, yaw = 0.30}
views.chestR = {down = 0.36, height = 0.62, width = 0.46, yaw = -0.30}
views.front = {down = 0.46, height = 0.80, width = 0.60, yaw = 0.25}
views.back = {down = 0.40, height = 0.80, width = 0.60, yaw = math.pi}
views.full = {y = 0.9, height = 2.15, width = 0.95, lift = 0.5}

local boots = {y = 0.283, height = 0.765, width = 0.61, lift = 0}
local overknees = {y = 0.425, height = 1.115, width = 0.64, lift = 0}
local longBriefs = {
    [19] = {down = 0.94, height = 1.03, width = 0.69},
    [21] = {down = 0.82, height = 0.80, width = 0.69},
    [33] = {down = 0.83, height = 0.82, width = 0.69},
    [39] = {down = 0.95, height = 1.04, width = 0.69},
    [40] = {down = 1.04, height = 1.21, width = 0.69},
}
longBriefs[37], longBriefs[41] = longBriefs[21], longBriefs[33]

-- Corvane lists the hems of its long underwear in millimetres.
local function underwear(look)
    local hem = Corvane.hem(look, "briefs")
    if hem then return longBriefs[hem < 330 and 40 or hem < 520 and 39 or 33] end
    return longBriefs[look.briefs] or views.waist
end

-- Leave room for long hems and shafts in both the thumbnails and the fitting mirror.
local function fitting(view, look)
    if view == views.mask and (look.mask == Masks.veil or look.mask == Masks.snorkel) then return views.head end
    if view == views.waist then return underwear(look) end
    if view ~= views.feet then return view end
    local cut = look.shoeCut or 1
    if cut == 148 or cut >= 58 and cut <= 67 then return overknees end
    if cut == 17 or cut == 41 or cut >= 48 and cut <= 57 then return boots end
    return view
end

function Framing.select(preview, name, look)
    preview.view = name
    preview.player.yaw = views[name].yaw or 0.16
    preview.zoom = (name == "full" or name == "torso" and look.jacket == 1 and look.coat == 1) and 0 or 1
end

-- A catalogue may focus another body part before the first garment is selected.
function Framing.capture(preview)
    return {view = preview.view, yaw = preview.player.yaw, zoom = preview.zoom}
end

function Framing.restore(preview, frame)
    preview.view, preview.player.yaw, preview.zoom = frame.view, frame.yaw, frame.zoom
    preview.notice = nil
end

-- Follow the posed wrist or knuckle through breathing and rotation, including its depth.
local function anchor(avatar, view, scale, yaw)
    local pose, motion = avatar.pose, avatar.motion
    local x, y, z = pose:point(view.bone, pose:pivot(view.bone))
    if view.to then
        local tx, ty, tz = pose:point(view.to, pose:pivot(view.to))
        x, y, z = (x+tx)/2, (y+ty)/2, (z+tz)/2
    end
    yaw = yaw or motion.yaw
    local c, s = math.cos(yaw) * scale, math.sin(yaw) * scale
    return x * c + z * s, (y + view.offset) * scale + motion.offset, z * c - x * s
end

-- How far turning the figure will move the framed centre sideways and in depth, in metres.
function Framing.shift(preview, yaw)
    local avatar, view = preview.avatar, preview.region
    local scale, before = avatar.motion.scale, avatar.motion.yaw
    if not view.bone then return (math.sin(before) - math.sin(yaw)) * 0.060 * scale, 0 end
    local x, _, z = anchor(avatar, view, scale, before)
    local tx, _, tz = anchor(avatar, view, scale, yaw)
    return tx - x, tz - z
end

-- The shadow pass poses the rig before the camera follows the selected joint.
-- Both ends of the hair zoom follow the rig so long cuts stay clear of the controls.
function Framing.place(preview, renderer, look, layout, time)
    local avatar, player, zoom = preview.avatar, preview.player, preview.zoom
    local w, h = layout.stage, layout.h
    local top = layout.previewBottom or (layout.angles[1] or layout.zoom).y
    local shoes = preview.view == "feet" and not preview.region
    if shoes and preview.notice then top = top - 31 end
    local fit = math.min(1, (top - 10) / (0.9 * h))
    local name = layout.gallery and "gallery" or preview.view or (layout.facial and "face" or "portrait")
    local view = preview.region or fitting(views[name], look)
    local scale = Stature.scale(look.body, look.height)
    local eye = Stature.eyeHeight(look.body, false, look.height)
    local y = view.down and eye - view.down * scale or (view.y or 0.87) * scale
    local base, span = 1, 2.38
    if view == views.hair then
        base, span = eye - 0.62 * scale, 2.58 * scale
    end
    local full = math.max(span / fit, 0.82 * scale * h / w)
    local header = layout.layers and layout.layers.y + layout.layers.h + 8
    local detail = header and view.height * h / (top - header) or shoes and view.height / fit or view.height
    local height = full * (1 - zoom) + math.max(detail, view.width * h / w) * scale * zoom
    local target = base * (1 - zoom) + y * zoom
    avatar:studioShadow(renderer, player, time, target, height + (view.bone and 0.65 or 0.40))
    local x, z = -math.sin(player.yaw) * 0.060 * scale, -0.10
    if view.bone then
        x, y, z = anchor(avatar, view, scale)
        target = 1 - zoom + y * zoom
    else
        local gain = avatar.motion.eyeY - eye
        local wide = view == views.hair and 1 or 0.5
        target = target + gain * (wide * (1 - zoom) + (view.lift or 1) * zoom)
    end
    local distance = height / (2 * math.tan(math.rad(13))) - z * zoom
    local cx = w / 2 + x * zoom * h / height
    local center = shoes and top * 0.50 or (layout.facial or preview.view) and top * 0.535 or h * 0.50
    if header then center = (top + header) / 2 end
    local cy = 0.46 * fit * h * (1 - zoom) + center * zoom
    return distance, target, height, cx, cy
end

-- Centre thumbnails on the item. The main view still shows the surrounding outfit.
local details = {
    chestL = {down = 0.35, height = 0.17, width = 0.17, side = -0.155},
    chestR = {down = 0.35, height = 0.17, width = 0.17, side = 0.155},
    front = {down = 0.46, height = 0.34, width = 0.30},
    back = {down = 0.37, height = 0.36, width = 0.36},
    galaL = {bone = "lowerarm_l", to = "hand_l", offset = -0.02, height = 0.84, width = 0.44},
    galaR = {bone = "lowerarm_r", to = "hand_r", offset = -0.02, height = 0.84, width = 0.44},
    eyes = {down = -0.002, height = 0.064, width = 0.070, side = 0.036},
    lips = {down = 0.066, height = 0.058, width = 0.064},
    face = {down = 0.028, height = 0.200, width = 0.190},
    portrait = {down = 0.006, height = 0.22, width = 0.235},
    briefsBack = {down = 0.74, height = 0.43, width = 0.51},
    mask = {down = 0.083, height = 0.28, width = 0.26, depth = 0.125},
    belt = {y = 0.97, height = 0.32, width = 0.55},
    harness = {down = 0.38, height = 0.66, width = 0.58},
    head = {down = -0.080, height = 0.46, width = 0.41},
    mascot = {down = -0.055, height = 0.88, width = 0.61},
}
local veil = {down = 0.02, height = 0.46, width = 0.44, depth = 0.06}
local leaves = {down = 0, height = 0.26, width = 0.285, depth = 0.135}
local guard = {down = 0.035, height = 0.37, width = 0.34, depth = 0.13}
local snorkel = {down = -0.045, height = 0.43, width = 0.39, depth = 0.10}
local tied = {down = -0.022, height = 0.40, width = 0.35}
local cuffs = {
    galaL = {bone = "hand_l", offset = 0, height = 0.45, width = 0.32},
    galaR = {bone = "hand_r", offset = 0, height = 0.45, width = 0.32},
}

-- Fit an already posed mannequin into a small clipped viewport without a separate shadow pass.
function Framing.tile(preview, renderer, rect)
    local avatar, player = preview.avatar, preview.player
    local look = avatar.look
    local view = details[preview.view] or fitting(views[preview.view], look)
    if cuffs[preview.view] then
        local glove = Armwear.gloves[look.armwear]
        if glove and glove.pack == "kaizeug" then view = cuffs[preview.view] end
    elseif view == details.head and (look.headwear == Headwear.skate or look.headwear == Headwear.polo) then
        view = tied
    elseif view == details.mask then
        if look.mask == Masks.veil then view = veil
        elseif Masks.eyesOnly(look) then view = leaves
        elseif look.mask == Masks.snorkel then view = snorkel
        elseif Masks.harness(look) then view = guard end
    end
    local scale = Stature.scale(look.body, look.height)
    local motion = avatar.motion
    local x, y = 0, view.down and motion.eyeY - view.down * scale
    if view.depth then x = -math.sin(player.yaw) * view.depth * scale end
    if view.side then x = view.side * math.cos(player.yaw) * scale end
    if view.y then y = (view.y + (view.lift or 1) * motion.gait.gain) * scale end
    if view.bone then x, y = anchor(avatar, view, scale) end
    local ratio = math.max(view.height / rect.h, view.width / rect.w) * scale
    local _, height = window.size()
    renderer:studio(height * ratio / (2 * math.tan(math.rad(13))), y, 26, rect.cx + x / ratio, rect.cy, false)
    avatar:draw(renderer, player, 0)
    renderer:finish()
end

return Framing
