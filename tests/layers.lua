local Layers = require("games.linden.character.layers")
local Look = require("games.linden.character.look")
local Studio = require("tests.studio")

-- Inspect just the independent parts while still loading each real mesh on the GPU.
local function check(look)
    local skin = {texture = {}, color = 0xe9c5af}
    local parts = {skin}
    local function add(name, file, kind, color, shape, library)
        local part = {kind = kind, color = color}
        if kind == 15 then
            assert(name == (look.shoes == 4 and "feetSock" or "anklesSock"))
            assert(file == "fabrics.png" and shape and library)
            part.mesh = library:part(name, {tucked = look.trousers == 8 and 0 or 1}, {})
        else
            assert(name == "shoes03" and file == "shoes03.jpg")
        end
        parts[#parts + 1] = part
        return part
    end
    local lower = {}
    Layers.fit(look, add, parts, {}, {}, function() return lower end)
    assert((parts.sole ~= nil) == (look.shoes < 4))
    local variants, exposed, classic, knitted = {}, 0, false, false
    for i = 2, #parts do
        local part = parts[i]
        assert(not part.transparent)
        assert(part.kind == 4 or part.mesh, "Missing skinned layer")
        if part.kind == 1 then
            assert(part.texture == lower and part.color == skin.color)
            exposed = exposed + 1
        elseif part.kind == 4 then
            classic = true
        elseif part.kind == 15 then
            assert(look.socks > 4 and part.color)
            assert(part.variant == 8193 + (look.body - 1) * 32768 + (look.socks - 4) * 131072)
            knitted = true
        else
            assert(part.kind == 14 and part.color and not variants[part.variant])
            variants[part.variant] = true
        end
    end
    local shorts = look.trousers == 8
    assert(classic == (not shorts and look.shoes == 1 and look.socks == 1))
    local extra = (shorts and 2 or 0) + (look.gloves > 1 and 1 or 0)
    assert(#parts == 2 + extra + (not classic and look.shoes < 4 and 1 or 0))
    assert(exposed == (shorts and 1 or 0) + (look.socks == 4 and 1 or 0))
    if shorts then assert(variants[look.lower or 5], "Missing opaque shorts") end
    if not classic and look.shoes < 4 then assert(variants[11 + look.shoes]) end
    if not classic and look.socks < 4 then assert(variants[5 + look.socks]) end
    assert(knitted == (look.socks > 4))
    if look.gloves > 1 then assert(variants[7 + look.gloves]) end
end

local function combinations(body)
    local look = Look.neutral()
    look.body = body
    for _, trousers in ipairs({1, 8}) do
        look.trousers = trousers
        for lower = 1, Look.limits.lower do
            look.lower = lower
            for shoes = 1, Look.limits.shoes do
                for socks = 1, Look.limits.socks do
                    for gloves = 1, Look.limits.gloves do
                        look.shoes, look.socks, look.gloves = shoes, socks, gloves
                        check(look)
                    end
                end
            end
        end
    end
    look.lower = nil
    check(look)
end

return function(renderer)
    for body = 1, 2 do combinations(body) end
    for _, code in ipairs({"1113121165566212", "2152651244565114", "4010700VVVVVVOOOOOF2", "24810X8TUjVHVVOOOOK2"}) do
        local look = Look.decode(Look.upgrade(code))
        assert(look.trousers == look.outfit and look.shoes == 1 and look.socks == 1 and look.gloves == 1)
        check(look)
    end
    Studio.sheet(renderer, "schichten", 5, 2, function(p, i)
        local look = Look.neutral()
        local choice = (i - 1) % 5 + 1
        look.body, look.lower = i <= 5 and 1 or 2, choice
        look.outfit, look.trousers = 8, 8
        look.shoes, look.socks = ({4, 2, 4, 3, 1})[choice], ({4, 2, 3, 1, 4})[choice]
        look.gloves, look.skin = ({1, 2, 3, 4, 1})[choice], choice
        look.build, look.fitness = choice % 2 == 0 and 1 or 9, 7
        p.yaw, p.state.look = ({0, -0.5, 2.95, 1.3, -0.24})[choice], Look.encode(look)
        return 9.0, 0.90
    end)
    Studio.sheet(renderer, "schuhe", 4, 4, function(p, i)
        local look = Look.neutral()
        look.shoes, look.socks = math.ceil(i / 4), (i - 1) % 4 + 1
        look.body = i % 2 + 1
        look.trousers = 8
        p.yaw, p.state.look = ({0.36, -1.30, 2.60, -0.5})[look.socks], Look.encode(look)
        return 3.05, 0.13
    end)
    Studio.sheet(renderer, "handschuhe", 3, 2, function(p, i)
        local look = Look.neutral()
        local choice = (i - 1) % 3 + 1
        look.body, look.gloves = i <= 3 and 1 or 2, choice + 1
        look.outfit, look.trousers = 8, 8
        p.yaw, p.state.look, p.state.wave = ({-0.8, 0.5, -1.3})[choice], Look.encode(look), 1.3
        p.center = -math.cos(p.yaw) * 0.42 / (0.48 * 2.7)
        return 2.7, look.body == 1 and 1.72 or 1.575
    end)
end
