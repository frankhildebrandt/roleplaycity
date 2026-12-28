-- Run without a graphics context. Measure the built pieces in metres, including the fitted scale.
if not Geometry then package.path = "./?/init.lua;" .. package.path end
local Accessories = require("games.linden.character.accessories")
local Headwear = require("games.linden.character.accessories.headwear")
local Fabrics = require("games.linden.character.fabrics")
local Look = require("games.linden.character.look")
local originalGeometry = Geometry

local function measure(points, colorIndex)
    return function(model, ...)
        assert(not model.uploaded)
        local color = select(colorIndex, ...)
        assert(color >= 0 and color <= 0xffffff)
        model.colors[color] = true
        model.calls = model.calls + 1
        for i = 1, points*3, 3 do
            local x, y, z = select(i, ...)
            assert(math.abs(x) < 0.25 and math.abs(y) < 0.27 and math.abs(z) < 0.25)
            model.width = math.max(model.width, math.abs(x))
            model.height = math.max(model.height, y)
            model.depth = math.max(model.depth, math.abs(z))
        end
    end
end

-- Intersect a vertical line with a triangle of the actual brim or crown.
local function height(x, z, ax, ay, az, bx, by, bz, cx, cy, cz)
    local u, v, s, t = bx-ax, bz-az, cx-ax, cz-az
    local area = u*t - s*v
    if math.abs(area) < 1e-12 then return end
    local a = ((x-ax)*t - (z-az)*s)/area
    local b = (u*(z-az) - v*(x-ax))/area
    if a >= 0 and b >= 0 and a+b <= 1 then return ay + a*(by-ay) + b*(cy-ay) end
end

local triangle = measure(3, 10)
local model = {tube = measure(2, 10), oval = measure(1, 8), box = measure(1, 7)}
function model:triangle(...)
    triangle(self, ...)
    self.top = math.max(self.top, height(0, 0, ...) or 0)
    for side = -1, 1, 2 do
        self.temple = math.min(self.temple, height(side*0.080, -0.010, ...) or 1)
        self.frame = math.min(self.frame, height(side*0.081, -0.112, ...) or 1)
    end
end

function model:upload()
    assert(self.calls > 0 and not self.uploaded)
    self.uploaded = true
end
Geometry = {new = function()
    return setmetatable({colors = {}, calls = 0, width = 0, height = 0, depth = 0,
                         top = 0, temple = 1, frame = 1}, {__index = model})
end}

local renderer = {}
function renderer:attach(piece, look, bone, x, y, z, yaw, pitch, roll)
    assert(not self.piece and piece.uploaded and bone == "head")
    assert(x == 0 and yaw == 0 and pitch == 0 and roll == 0)
    assert(y == (look.body == 1 and 1.700 or 1.588) and z == (look.body == 1 and -0.054 or -0.046))
    self.piece = piece
end

local function draw(look, distance)
    renderer.piece = nil
    Accessories.draw(renderer, look, look, distance)
    return renderer.piece
end

-- A code with no extended slots must still select exactly one of the original four settings.
local function classics(body)
    local look = Look.neutral()
    look.body = body
    for hat = 1, 4 do
        look.hat = hat
        local restored = Look.decode(Look.encode(look))
        restored.headwear, restored.hatColor = nil, nil
        local original = draw(restored)
        assert((original ~= nil) == (hat > 1))
        restored.headwear, restored.hatColor = 1, 16
        assert(draw(restored) == original)
    end
end

local function fit(look)
    local previous
    for profile = 1, 3 do
        look.profile, look.shape, look.hair = profile, 5, 8
        local normal = draw(look)
        if previous then assert(normal.height ~= previous.height or normal.depth ~= previous.depth) end
        previous = normal
        look.shape = 1
        assert(draw(look).width > normal.width)
        look.shape = 9
        assert(draw(look).height < normal.height)
        look.shape, look.hair = 5, 9
        local bald = draw(look)
        assert(bald.width < normal.width and bald.depth < normal.depth and bald.height < normal.height)
    end
end

-- Reference landmarks on the unscaled head. Only the flower crown leaves the top open.
local function clearance(piece, id)
    assert(piece.temple > 0.029 and piece.frame > 0.022, "Hat crosses the glasses")
    assert((piece.top > 0.120) == (id ~= 11), Headwear.names[id])
end

assert(Headwear.names[1] == "Standard" and #Headwear.names == 17)
for body = 1, 2 do
    classics(body)
    local silhouettes = {}
    for id = 2, #Headwear.names do
        local look = Look.neutral()
        look.body, look.headwear, look.hatColor = body, id, 1
        local near = assert(draw(look))
        local size = ("%.3f %.3f %.3f"):format(near.width, near.height, near.depth)
        assert(not silhouettes[size], Headwear.names[id])
        silhouettes[size] = true
        look.hat, look.hair = 4, 8
        assert(draw(look, 11.99) == near)
        local far = draw(look, 12)
        assert(far ~= near and draw(look, 25) == far and far.calls <= near.calls)
        if body == 1 then
            clearance(near, id)
            clearance(far, id)
        end
        assert(far.colors[Fabrics.palette[1]])
        for dye, color in ipairs(Fabrics.palette) do
            look.hatColor = dye
            local piece = draw(look)
            assert(piece.colors[color] and piece.width == near.width)
            assert((piece == near) == (dye == 1))
        end
        fit(look)
        look.costume = 17
        assert(not draw(look))
    end
end
Geometry = originalGeometry
print("PASS headwear | 16 silhouettes, all dyes, three profiles per rig, legacy hats and distance")
