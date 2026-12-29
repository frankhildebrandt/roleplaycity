local Eyewear = require("games.linden.character.accessories.eyewear")
local abs = math.abs

-- Centre and side drops from the eyes, half-width and depths across half the face.
local profile = {
    {13, 30, 72, 179, 170, 159, 154, 148, 138, 108},
    {26, 34, 72, 188, 182, 170, 161, 152, 140, 108},
    {42, 42, 71, 192, 188, 176, 166, 154, 140, 107},
    {61, 51, 70, 187, 183, 174, 164, 151, 137, 103},
    {82, 61, 69, 182, 179, 172, 162, 149, 135, 101},
    {103, 70, 68, 174, 171, 166, 156, 145, 131, 104},
    {122, 76, 67, 166, 163, 158, 150, 140, 125, 103},
    {136, 81, 65, 138, 137, 135, 132, 127, 118, 101},
}

-- Lower the upper seam under the lenses. The second profile sits lower on the shorter rig.
local function rim(look)
    if (look.eyewear or 1) > 1 then return Eyewear.rim(look) end
    if (look.glasses or 1) == 1 then return 0 end
    local drop = look.body == 2 and look.profile == 2 and 5 or 0
    return (look.glasses == 3 and 18 or 31) + drop
end

-- The cheeks move mostly sideways. The nose and chin need separate room towards the front.
local function fit(look)
    local female = look.body == 2
    local round = math.max(0, 5 - (look.shape or 5)) / 4
    local cheeks = math.max(0, (look.cheeks or 5) - 5) / 4
    local bones = math.max(0, (look.bones or 4) - 4) / 3
    local jaw = math.max(0, (look.jaw or 4) - 4) / 3
    local deep = look.profile == 3
    local wide = look.profile == 2 and not female
    local width = 6 * round + 3 * cheeks + 2 * bones + jaw + (wide and 3 or 0)
    local side = 4 * cheeks + 3 * bones + (wide and 7 or 0) + (female and 4 or 0) + (deep and 3 or 0)
    local nose = 1.7 * ((look.depth or 4) - 4)
    local bridge = (look.bridge or 4) - 4
    if look.mask >= 5 then
        bridge = math.max(bridge, bridge*0.3) + 0.9*math.max(0, (look.tip or 4)-4)
    end
    if (look.glasses or 1) > 1 or (look.eyewear or 1) > 1 then
        bridge = bridge + math.max(0, 4 - (look.noseLength or 4)) + 0.5 * math.max(0, (look.nose or 5) - 5)
    end
    local tip = math.max(0, 4 - (look.tip or 4))
    local chin = 1.5 * ((look.chin or 5) - 5) + (deep and 9 or 0)
    local lips = 0.65 * math.max(0, (look.lips or 5) - 5)
    local drop = 2.7 * ((look.chinHeight or 4) - 4) + (look.age or 1) - 1
    return {width = width, side = side, nose = nose, bridge = bridge, tip = tip, chin = chin, lips = lips, drop = drop,
            female = female, rim = rim(look)}
end

-- Bridge and tip insets, rear reach above the ear and at the nape, and neck half-width.
-- Measurements are relative to the head attachment, as in the released panel profile.
local heads = {
    {{9, 5, 46, 20, 63}, {16, 13, 48, 12, 63}, {14, 8, 48, 20, 65}},
    {{2, 4, 45, 13, 58}, {20, 17, 37, 6, 52}, {7, 5, 47, 11, 58}},
}

local function section(row, shape, bandana)
    local center, side, w = unpack(row)
    local points = {}
    local lower = math.min(1, math.max(0, (center-60)/43))
    local bridge = math.max(0, (40-center)/27)
    local nose = math.min(1, math.max(0, (82-center)/30))
    local front = shape.nose * nose + shape.bridge * bridge + shape.tip * (1-bridge) * nose + shape.chin * lower
    front = front + shape.lips * math.max(0, 1-abs(center-87)/25)
    for i = -6, 6 do
        local t = abs(i) / 6
        local x = (w + shape.width) * i / 6
        local y = center + (side-center)*t^(center > 100 and 3 or 2)
        y = y + shape.drop * math.max(0, (center-90)/46) * (1-t*t)
        local d = row[abs(i)+4] + front * (1-t*t) + shape.side * t*t
        if shape.rim > 0 and center < 61 then
            local dip = shape.bridgeInset and (x/27)^2 or abs(x)/27
            local edge = shape.rim - math.max(0, shape.rim-20) * math.max(0, 1-dip)
            local shift = math.max(0, edge-13-17*t*t) * (61-center)/48
            y, d = y + shift, d + shift * math.max(0, (42-center)/75)
        end
        if bandana then
            local tail = math.max(0, (center-80)/56) * (1-t)
            y, d = y + 24*tail, d + 19*tail
        elseif shape.bridgeInset then
            local inset = shape.tipInset + (shape.bridgeInset-shape.tipInset)*bridge
            d = d - inset*nose*math.max(0, 1-1.8*t)
            local cheek = math.min(1, math.max(0, 3*t-(front > 0 and 0.55 or 0)))
            d = d + bridge*(2.5-front*cheek)*(1-t*t)
            x = x + (center/30-3+3*shape.square)*t*t*i/6
        end
        points[i+7] = {x, -y*(shape.female and 0.91 or 1), -d + (shape.female and 14 or 0)}
    end
    return points
end

return function(look)
    local rows, shape = {}, fit(look)
    if look.mask >= 5 then
        local head = heads[look.body][look.profile or 1]
        shape.bridgeInset, shape.tipInset, shape.rear, shape.nape, shape.neck = unpack(head)
        shape.round = math.max(0, 5-(look.shape or 5))/4
        shape.square = math.max(0, (look.shape or 5)-5)/4
        shape.ear = ((look.ears or 4)-4)/3
    end
    for i, row in ipairs(profile) do rows[i] = section(row, shape, look.mask == 4) end
    return rows, shape
end
