local bill = require("games.linden.character.accessories.hat_bill")
local loft = require("games.linden.character.accessories.hat_loft")
local Headwear = require("games.linden.character.accessories.headwear")
local Masks = require("games.linden.character.accessories.mask_layers")
local Mesh = require("games.linden.character.accessories.mesh")
local sin, cos, pi = math.sin, math.cos, math.pi
local navy, seam, lining = 0x234556, 0x436978, 0x142935

local function cap(mesh, far)
    local function dome(x, y, z, angle)
        local curve = 1 + 0.048 * sin(angle*2)^2
        return {x*curve, y - z*0.12, z*curve}
    end
    local panels = {
        {31, 72, 94}, {31, 87, 114, lining}, {17, 88, 115, lining},
        {20, 90, 117, seam}, {29, 90, 117, navy},
        {30, 90, 117, seam}, {57, 89, 115, navy}, {82, 84, 108, navy}, {104, 74, 95, navy},
        {121, 57, 76, navy}, {132, 37, 49, navy}, {138, 18, 24, navy}, {140, 0, 0, navy},
    }
    panels = loft(mesh, panels, far, dome)
    bill(mesh, far, {width = 81, reach = 65, base = 27, slope = 0.12, rise = -4, drop = 7},
         navy, 0xd7b67a, lining, seam)
    if far then return end
    for i = 0, 5 do
        local angle = (i+0.5) * pi / 3
        local last
        for j = 6, #panels do
            local y, w, d = unpack(panels[j])
            local p = dome(w*sin(angle), y, -d*cos(angle), angle)
            if last then mesh:tube(last, p, 0.95, seam, nil, 4) end
            last = p
        end
    end
    mesh:oval(0, 140, 0, 8, 4, 8, seam, 12)
    local a, b = {0, 53, -118}, {0, 89, -112}
    mesh:triangle(a, {-16, 74, -116}, b, 0xe9c889)
    mesh:triangle(b, {16, 74, -116}, a, 0xffe6b2)
end

local function beanie(mesh, far)
    local wool, hem, fold = 0xb4522e, 0xdb713f, 0x793720
    loft(mesh, {
        {32, 72, 96}, {32, 90, 117, fold}, {13, 92, 119, fold}, {17, 96, 123, hem}, {49, 96, 122, hem},
        {53, 93, 119, hem}, {53, 87, 113, fold}, {58, 90, 115, wool}, {83, 87, 109, wool},
        {106, 79, 99, wool}, {127, 65, 81, wool}, {143, 43, 51, wool},
        {150, 18, 22, wool}, {147, 0, 0, fold},
    }, far, function(x, y, z, angle)
        local rib = (y <= 53 and 0.009 or 0.005) * cos(56*angle)
        local curve = 1 + rib + 0.055 * sin(angle*2)^2
        return {x*curve, y - z*0.14, z*curve + math.max(0, y-86)*0.18}
    end, far and 28 or 112)
    mesh:box(0, 43, -124, 29, 19, 3.5, 0xefe0bd)
    mesh:box(0, 43, -126, 16, 4, 1, 0x653a2c)
end

local function fedora(mesh, far)
    local felt, edge, band = 0x83573c, 0xab7956, 0x362b2b
    loft(mesh, {
        {31, 72, 97}, {31, 89, 115, 0x644331}, {22, 90, 117, 0x644331},
        {22, 139, 158, 0x644331}, {24, 141, 160, edge},
        {27, 139, 158, edge}, {27, 92, 119, felt}, {30, 92, 119, felt},
        {32, 93, 120, band}, {55, 92, 119, band}, {57, 90, 117, 0x52403b},
        {91, 85, 111, felt}, {126, 76, 99, felt}, {137, 71, 94, felt}, {141, 64, 87, felt},
        {141, 56, 76, felt}, {132, 40, 54, 0x714832}, {130, 0, 0, felt},
    }, far, function(x, y, z, angle)
        local turn = math.max(0, math.abs(x)-86)^2 * 0.005
        local pinch = math.max(0, y-62) * math.max(0, -z-34) * 0.000035
        return {x*(1-pinch), y + turn - z*0.055, z}
    end)
    mesh:box(92, 43, 0, 5, 19, 31, 0x473337)
    mesh:box(95, 43, 0, 3, 21, 8, 0xd9a35f)
end

local styles = {[2] = cap, [3] = beanie, [4] = fedora}

-- Width, crown height and depth at the temples on each profile, including the tucked hair.
local profiles = {
    {{1, 1, 1}, {1, 1, 1.04}, {1, 1.01, 1.04}},
    {{0.99, 1, 0.97}, {0.95, 0.94, 0.92}, {1, 1, 1}},
}

-- Spectacles and the domino push the brim up at the front.
local function seat(look)
    local male, cut, tilt = look.body == 1, look.headwear or 1, 0
    if (look.eyewear or 1) > 1 or look.mask == Masks.domino then
        tilt = cut == 1 and (look.hat == 2 and 0.18 or 0.115) or Headwear.tilt[cut]
    end
    return 0, male and 1.700 or 1.588, male and -0.054 or -0.046, tilt or 0
end

local hat = Mesh.cached(function(mesh, look, far)
    local width, height, depth = unpack(profiles[look.body][look.profile or 1])
    local shape = ((look.shape or 5) - 5) / 4
    local tucked = look.hair ~= 9
    width = width + 0.065 * math.max(0, -shape)
    height = height - 0.04 * math.max(0, shape)
    if not tucked then width, height, depth = width-0.03, height-0.035, depth-0.02 end
    mesh:scale(width, height, depth)
    if (look.headwear or 1) > 1 then
        Headwear.build(mesh, look, far)
    else
        styles[look.hat](mesh, far)
    end
    if mesh.geometry.smooth and look.headwear ~= Headwear.paperBoat then mesh.geometry:smooth(44) end
end, seat)

return function(renderer, pose, look, far)
    local cut = look.headwear or 1
    local strap = cut == Headwear.rescue or cut == Headwear.summit or cut == Headwear.skate or cut == Headwear.polo
    local key = string.char(look.body, cut, cut == 1 and look.hat or (look.hatColor or 1),
                            far and 1 or 0, look.profile or 1, 16 * (look.shape or 5),
                            look.hair == 9 and 1 or 0, strap and 16 * (look.chinHeight or 4) or 0,
                            look.top == 226 and cut == 18 and 1 or 0)
    local model = hat(look, key, far)
    local x, y, z, tilt = seat(look)
    renderer:attach(model, pose, "head", x, y, z, 0, tilt, 0)
end
