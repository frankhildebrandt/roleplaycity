local Kinds = require("games.linden.closet.kinds")
local Look = require("games.linden.character.look")
local Clothing = require("games.linden.character.clothing")
local Holdings = require("tests.holdings")
local Pieces = require("games.linden.character.separates")

-- Every slot must be selectable in the shop and independently wearable once acquired.
local function checkChoices(body)
    local before = Look.neutral()
    before.body = body
    local code = Look.encode(before)
    local owned, look = Holdings.initial(code), Look.decode(code)
    for key in pairs(Clothing.labels) do assert(Kinds.garment(key), key) end
    for _, key in ipairs(Look.fields) do
        if Kinds.garment(key) then
            for value = 1, Look.limits[key] do
                look[key] = value
                local acquired = Holdings.add(owned, look)
                assert(Holdings.valid(acquired) and Holdings.accept(acquired, before, look), key)
            end
            look[key] = before[key]
        end
    end
end

-- Capture the weights at mesh creation, before the next layer changes the target table.
local function rig(path)
    local function part(_, name, targets)
        local function weight(key)
            return (targets[key .. "-incr"] or 0) - (targets[key .. "-decr"] or 0)
        end
        return {hangs = function() end, name = name, path = path, build = weight("build"), fitness = weight("fitness"),
                short = targets.short, tucked = targets.tucked, nose = targets["nose-incr"] or 0,
                depth = targets["depth-incr"] or 0}
    end
    return {part = part, pose = function() return path end}
end

-- Keep the doubles and both mesh caches isolated from the real rigs, even in a graphics run.
local function wardrobe()
    local env = setmetatable({Rig = {new = rig}, Surface = {new = function() return {} end}}, {__index = _G})
    local loaded = {["games.linden.character.look"] = Look}
    function env.require(name)
        if not loaded[name] then
            loaded[name] = setfenv(assert(loadfile(name:gsub("%.", "/") .. ".lua")), env)()
        end
        return loaded[name]
    end
    return env.require("games.linden.character.wardrobe"), env.require("games.linden.character.skin_photos")
end

-- The caches hold photographs weakly. A collection right before the claim must not lose a new one.
local function checkCollection()
    local fresh, photos = wardrobe()
    local claim = photos.use
    function photos.use(...)
        collectgarbage()
        return assert(claim(...), "A new skin photograph was collected before its outfit claimed it")
    end
    fresh.fit(Look.neutral())
end
checkCollection()

local Wardrobe = wardrobe()
local frames = {"frame", "reader", "round"}
local sets = {"male_casualsuit01", "male_casualsuit05", "male_elegantsuit01", "male_casualsuit06",
              "male_casualsuit02", "male_casualsuit03", "male_worksuit01"}

local function check(look, body)
    local pose, parts = Wardrobe.fit(look)
    local library = "assets/characters/" .. body .. ".glb"
    local layers = "assets/characters/layers-" .. body .. ".glb"
    local separates = "assets/characters/separates-" .. body .. ".glb"
    assert(pose == library)
    local worn, trousers, glasses = {}
    for _, part in ipairs(parts) do
        local mesh, kind = part.mesh, part.kind
        local name = mesh.name
        if kind == 1 or kind == 4 or kind == 14 or kind == 15 then
            assert(not part.transparent and (mesh.path == library or mesh.path == layers or mesh.path == separates), name)
            if name ~= "shoes03" and name ~= "footwear" then
                assert(math.abs(mesh.build - (look.build-5)/4) < 1e-6, name .. " build")
                assert(math.abs(mesh.fitness - (look.fitness-4)/3) < 1e-6, name .. " fitness")
            end
            if name:match("^trousers") or name:match("^denim") then trousers = tonumber(name:match("%d+$")) end
            worn[name] = part
        elseif kind == 9 then
            assert(mesh.nose == math.max(0, look.nose-5)/4, "Stale frame width")
            assert(math.abs(mesh.depth - math.max(0, look.depth-4)/3) < 1e-6, "Stale frame depth")
            glasses = name
        end
    end
    assert(glasses == frames[look.glasses-1])
    local view = Pieces.view(look)
    local upper = view.outfit
    assert((view.jacket == 1) == (worn["jacket" .. view.jacket] == nil))
    if view.coat == 22 then assert(worn.openCoat22) end
    if sets[upper] and upper == look.trousers and view.jacket == 1 then
        assert(worn[sets[upper]] and worn[sets[upper]].kind == 4, "Missing matching set")
    else
        if view.top > 1 then
            assert(worn["top" .. view.top] and worn["topTrim" .. view.top])
        elseif view.vest > 1 then
            assert(worn["vest" .. view.vest] and worn["vestTrim" .. view.vest])
        else
            assert(worn["upper" .. upper] and worn["upper" .. upper].kind == 4, "Missing opaque top")
        end
        if look.trousers ~= 8 then assert(trousers == look.trousers, "Wrong trousers") end
    end
    local bare = look.trousers == 8
    if bare then
        assert(not trousers, "Unexpected trousers over base layer")
        local shorts = assert(worn.shorts, "Missing opaque base layer")
        assert(worn.legs and shorts.kind == 14 and shorts.variant == (look.lower or 5))
        assert(shorts.mesh.short == ((look.lower == 3 or look.lower == 4) and 1 or 0))
    else
        assert(not worn.shorts and not worn.legs)
    end
    assert((worn.gloves ~= nil) == (look.gloves > 1))
    if worn.gloves then assert(worn.gloves.variant == 7 + look.gloves) end
    if not bare and look.shoes == 1 and look.socks == 1 then
        assert(worn.shoes03)
    else
        assert((worn.footwear ~= nil) == (look.shoes < 4))
        local foot = look.shoes < 4 and "ankles" or "feet"
        local layer = assert(worn[look.socks < 4 and foot .. "Sock" or foot])
        assert(layer.mesh.tucked == (bare and 0 or 1))
    end
end

-- Vary the independent layers for every cut without multiplying the entire search space.
local count = 0
local function checkCuts(look, body)
    for top = 1, Look.limits.outfit do
        for bottom = 1, Look.limits.trousers do
            for jacket = 1, Look.limits.jacket do
                look.outfit, look.trousers, look.jacket = top, bottom, jacket
                look.gloves = (top+bottom+look.build)%4+1
                look.socks = (bottom+jacket+look.fitness)%4+1
                look.shoes, look.lower = (top+bottom+jacket)%4+1, count%5+1
                look.glasses, look.nose, look.depth = (top+look.fitness)%4+1, top+1, bottom%7+1
                local decoded = Look.decode(Look.encode(look))
                for slot in pairs(Clothing.labels) do assert(decoded[slot] == look[slot], slot) end
                check(decoded, body)
                count = count + 1
            end
        end
    end
end

for id, body in ipairs({"male", "female"}) do
    checkChoices(id)
    local look = Look.neutral()
    look.body, look.hair = id, 9
    for build = 1, Look.limits.build do
        for fitness = 1, Look.limits.fitness do
            look.build, look.fitness = build, fitness
            checkCuts(look, body)
        end
    end
    look.lower = nil
    check(look, body)
end
print("PASS wardrobe fit | " .. count .. " cut and shape combinations on both rigs")
