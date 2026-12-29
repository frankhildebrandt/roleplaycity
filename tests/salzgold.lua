-- Run with luajit tests/salzgold.lua. Count geometry independently of finish and dye.
if not Geometry then package.path = "./?/init.lua;" .. package.path end
local Accessories = require("games.linden.character.accessories")
local Clothing = require("games.linden.character.clothing")
local Eyewear = require("games.linden.character.accessories.eyewear")
local Look = require("games.linden.character.look")
local fingers = {"thumb_02", "index_01", "middle_01", "ring_01", "pinky_01"}
local previous = Geometry
local Model = {}
Model.__index = Model

function Model.new()
    return setmetatable({faces = 0, tubes = 0, ovals = 0, boxes = 0}, Model)
end

function Model:triangle()
    self.faces = self.faces + 1
end

function Model:box()
    self.faces, self.boxes = self.faces + 12, self.boxes + 1
end

function Model:tube(_, _, _, _, _, _, base, tip, sides)
    assert(base > 0 and tip > 0)
    self.faces, self.tubes = self.faces + 4*sides, self.tubes + 1
end

function Model:oval(_, _, _, _, _, _, sides)
    self.faces, self.ovals = self.faces + 2*sides*(math.floor(sides/2)-1), self.ovals + 1
end

function Model:upload()
    assert(self.faces > 0 and self.faces < 5500)
    self.shape = table.concat({self.faces, self.tubes, self.ovals, self.boxes}, "/")
end

-- Release the weak look keys, then the associated meshes built by the previous geometry backend.
local function geometry(backend)
    collectgarbage()
    collectgarbage()
    Geometry = backend
end

local function fitted(look, distance, expected)
    local models, count = {}, 0
    local function attach(_, model, _, joint)
        assert(not models[joint] and model.shape)
        models[joint], count = model, count + 1
    end
    Accessories.draw({attach = attach}, {}, look, distance)
    assert(count == expected, count)
    return models
end

-- Test both sides of a single gauntlet, including the storm cuff over a long sleeve.
local function checkCuffs(look, near, saved)
    for side = 2, 3 do
        local hand, other = side == 2 and "l" or "r", side == 2 and "r" or "l"
        local joint = "lowerarm_" .. hand
        look.armSide, look.armwear, look.armEnd = side, 18, 1
        local cuff = fitted(look, 0, 13)
        assert(cuff[joint] ~= near[joint] and cuff["lowerarm_" .. other] == near["lowerarm_" .. other])
        assert(cuff["index_01_" .. hand] == near["index_01_" .. hand])
        look.armwear, look.outfit, look.top = 33, 8, 65
        local storm = fitted(look, 0, 13)
        look.outfit, look.top = 4, 1
        assert(storm[joint] ~= near[joint] and storm[joint] == fitted(look, 0, 13)[joint])
        look.armwear, look.armEnd = 34, 3
        local boxing = fitted(look, 0, 7)
        assert(not boxing[joint] and boxing["lowerarm_" .. other] == near["lowerarm_" .. other])
        for _, finger in ipairs(fingers) do
            assert(not boxing[finger .. "_" .. hand] and boxing[finger .. "_" .. other] == near[finger .. "_" .. other])
        end
        look.armwear, look.armSide, look.armEnd = 1, 1, 1
        assert(Look.encode(look) == saved and fitted(look, 0, 13)[joint] == near[joint])
    end
end

-- A matched pair shares the same piece on each corresponding finger, with independent storage.
local function check(body, cut, shapes)
    local look = Look.neutral()
    look.body, look.outfit = body, 4
    look.neck, look.wristL, look.wristR = cut, cut, cut
    for i = 1, 5 do
        look["ringL" .. i], look["ringR" .. i] = cut, cut
    end
    local saved = Look.encode(look)
    local near = fitted(Look.decode(saved), 0, 13)
    for _, joint in ipairs({"spine_03", "lowerarm_r", "middle_01_r"}) do
        local shape = near[joint].shape
        assert(not shapes[shape], joint)
        shapes[shape] = true
    end
    for _, finger in ipairs(fingers) do
        assert(near[finger .. "_l"] and near[finger .. "_l"] == near[finger .. "_r"])
    end
    local far = fitted(look, 4, 3)
    assert(far.spine_03.faces < near.spine_03.faces and far.spine_03.faces < 1200)
    assert(fitted(look, 10, 2).lowerarm_l == near.lowerarm_l)
    fitted(look, 12, 0)
    checkCuffs(look, near, saved)
end

geometry(Model)
for i, maker in ipairs({"kaimetrik", "bogenkoje", "flutlauf", "kaimetrik", "bogenkoje", "faltlicht"}) do
    assert(Eyewear.brand[45+i] == maker and Eyewear.clear(45+i) == (i <= 3))
end
for body = 1, 2 do
    local shapes = {}
    for cut = 13, 16 do
        assert(Clothing.labels.wristL[cut] == Clothing.labels.wristR[cut])
        check(body, cut, shapes)
    end
end
geometry(previous)
print("PASS salzgold | 18 designs, both rigs, ten fingers, cuff and glove sides, distance and geometry budgets")
