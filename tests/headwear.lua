-- Run without a graphics context. Measure the built pieces in metres, including the fitted scale.
if not Geometry then package.path = "./?/init.lua;" .. package.path end
local Accessories = require("games.linden.character.accessories")
local Headwear = require("games.linden.character.accessories.headwear")
local Fabrics = require("games.linden.character.fabrics")
local Look = require("games.linden.character.look")
local originalGeometry = Geometry

local abs, max, min = math.abs, math.max, math.min

local function begin(model, color)
    assert(not model.uploaded and not model.smoothed)
    assert(color >= 0 and color <= 0xffffff)
    model.colors[color] = true
    model.calls = model.calls + 1
end

-- Fixed arguments keep this on compiled traces. It runs for every corner of every hat.
local function measure(model, x, y, z)
    assert(abs(x) < 0.25 and abs(y) < 0.27 and abs(z) < 0.25)
    if Geometry.front and abs(x) <= 0.085 then
        local depth = Geometry.front - z*Geometry.cos - y*Geometry.sin
        local rise = y*Geometry.cos - z*Geometry.sin
        if depth >= 0.120 and depth <= 0.181 and rise >= -0.040 then
            assert(rise > 0.031, "Brim intersects the tall frame")
        end
    end
    model.width = max(model.width, abs(x))
    model.height = max(model.height, y)
    model.depth = max(model.depth, abs(z))
    model.front = min(model.front, z)
    model.back = max(model.back, z)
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

local model = {}
function model:tube(ax, ay, az, bx, by, bz, _, _, _, color)
    begin(self, color)
    measure(self, ax, ay, az)
    measure(self, bx, by, bz)
end

function model:oval(x, y, z, _, _, _, _, color)
    begin(self, color)
    measure(self, x, y, z)
end

function model:box(x, y, z, _, _, _, color)
    begin(self, color)
    measure(self, x, y, z)
end

function model:triangle(ax, ay, az, bx, by, bz, cx, cy, cz, color)
    begin(self, color)
    measure(self, ax, ay, az)
    measure(self, bx, by, bz)
    measure(self, cx, cy, cz)
    if not Geometry.sample then return end
    self.top = max(self.top, height(0, 0, ax, ay, az, bx, by, bz, cx, cy, cz) or 0)
    if Geometry.bill then
        self.center = max(self.center, height(0, Geometry.bill, ax, ay, az, bx, by, bz, cx, cy, cz) or 0)
        self.side = max(self.side, height(0.060, Geometry.bill, ax, ay, az, bx, by, bz, cx, cy, cz) or 0)
    end
    for side = -1, 1, 2 do
        self.temple = min(self.temple, height(side*0.080, -0.010, ax, ay, az, bx, by, bz, cx, cy, cz) or 1)
        self.frame = min(self.frame, height(side*0.081, -0.112, ax, ay, az, bx, by, bz, cx, cy, cz) or 1)
        self.high = min(self.high, height(side*0.076, -0.109, ax, ay, az, bx, by, bz, cx, cy, cz) or 1)
    end
end

function model:smooth(degrees)
    assert(self.calls > 0 and not self.uploaded and not self.smoothed)
    assert(degrees >= 30 and degrees < 90)
    self.smoothed = true
end

function model:upload()
    assert(self.calls > 0 and not self.uploaded)
    self.uploaded = true
end
Geometry = {new = function()
    return setmetatable({colors = {}, calls = 0, width = 0, height = 0, depth = 0,
                         front = 0, back = 0, top = 0, temple = 1, frame = 1, high = 1,
                         center = 0, side = 0}, {__index = model})
end}

local renderer = {}
function renderer:attach(piece, look, bone, x, y, z, yaw, pitch, roll)
    if bone == "spine_03" then
        assert(look.headwear == Headwear.studio and self.piece and piece.uploaded)
        self.headset = piece
        return
    end
    assert(not self.piece and piece.uploaded and bone == "head")
    assert(x == 0 and yaw == 0 and roll == 0)
    assert((piece.smoothed == true) == (look.headwear ~= 17))
    if (look.eyewear or 1) == 1 then
        assert(pitch == 0)
    elseif (look.headwear or 1) == 1 then
        assert(pitch == (look.hat == 2 and 0.18 or 0.115))
    end
    assert(y == (look.body == 1 and 1.700 or 1.588) and z == (look.body == 1 and -0.054 or -0.046))
    self.piece, self.pitch = piece, pitch
    Geometry.front, Geometry.sample = nil, false
end

local function draw(look, distance)
    local id = look.headwear or 1
    Geometry.sample = look.body == 1 and (id == 1 or look.hatColor == 1)
    Geometry.bill = id >= 18 and (id == 25 and 0.145 or -0.145)
    if id >= 33 and look.hatColor == 1 and not Headwear.fullFace(look) then
        local tilt = Headwear.tilt[id]
        Geometry.front = look.body == 1 and 0.054 or 0.046
        Geometry.sin, Geometry.cos = math.sin(tilt), math.cos(tilt)
    else
        Geometry.front = nil
    end
    renderer.piece, renderer.headset = nil, nil
    Accessories.draw(renderer, look, look, distance)
    assert((renderer.headset ~= nil) == (renderer.piece ~= nil and id == Headwear.studio))
    return renderer.piece
end

-- Changing frames must only rotate the cached hat. Check the upper outside corner of the tallest frame.
local function eyewear(look, piece, distance)
    for frame = 2, Look.limits.eyewear do
        look.eyewear = frame
        assert(draw(look, distance) == piece)
        local angle = renderer.pitch
        assert(angle >= 0 and angle <= 0.18)
        if look.body == 1 and not Headwear.fullFace(look) then
            assert(piece.high*math.cos(angle) + 0.109*math.sin(angle) > 0.036)
        end
    end
    look.eyewear = 1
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
        restored.headwear, restored.hatColor = 1, #Fabrics.palette
        assert(draw(restored) == original)
        if original then
            eyewear(restored, original)
            eyewear(restored, draw(restored, 12), 12)
        end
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

-- Open bands and the split headphone bow leave the very centre of the crown bare.
local function clearance(piece, id)
    if id == Headwear.road or id == Headwear.flame then
        assert(piece.front < -0.126 and piece.width > 0.097 and piece.top > 0.124)
        return
    end
    assert(piece.temple > 0.029 and piece.frame > 0.022, "Hat crosses the glasses")
    local open = id == 11 or id == 31 or id == Headwear.headphones or id == Headwear.visor or id == Headwear.lamp
        or id == Headwear.shades
    assert((piece.top > 0.120) ~= open, Headwear.names[id])
    if id >= 18 and id <= 25 or id == 27 then
        assert((piece.front < -0.170) == (id ~= 25))
        assert((piece.back > 0.170) == (id == 25))
        local curve = piece.center - piece.side
        assert(piece.side > 0.015 and curve > 0.001)
        assert((curve < 0.005) == (id == 20 or id == 23), Headwear.names[id])
    end
end

assert(Headwear.names[1] == "Standard" and #Headwear.names == 77)
assert(Look.limits.headwear == #Headwear.names)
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
        eyewear(look, near)
        eyewear(look, far, 12)
        if id == 17 then assert(near.calls == 74 and far.calls == 74) end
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
        look.hatColor = 1
        fit(look)
        look.costume = 17
        assert(not draw(look))
    end
end
Geometry = originalGeometry
print(("PASS headwear | %d cuts, %d dyes, %d frames, three profiles per rig, legacy hats and distance")
      :format(#Headwear.names-1, #Fabrics.palette, Look.limits.eyewear-1))
