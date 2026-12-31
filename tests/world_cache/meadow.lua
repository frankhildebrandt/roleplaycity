-- Two shared trees, a floor and some loose geometry. The colour stands for what a designer may change.
local function tree(g, key, x, height)
    if not Geometry.planted(key) then
        local model = Geometry.new()
        model:plant(0, 0, 0, 1, 1, key, 0)
        model:tube(0, 0, 0, 0, 1, 0, 0.1, 0.05, 6, 0x665544)
        model:grass(0, 0, 0, key, 1, 8, 0x2c112233, 0x2c222222, 0x2c334455, 0x2c445566)
        model:still()
    end
    assert(g:plant(x, 0, 2, height, 1, key, 0.3 * x))
    g:still()
end

-- A model that is copied in several colours, one that is made from it, and a change to the first one afterwards.
local function crates(g, color)
    local crate, stack = Geometry.new(), Geometry.new()
    crate:box(0, 0.5, 0, 1, 1, 1, 1)
    crate:oval(0, 1.2, 0, 0.3, 0.3, 0.3, 8, 2)
    stack:stamp(crate, 0, 0, 0, 0, {1, 2})
    stack:stamp(crate, 0, 1, 0, 0.5, {2, 1})
    crate:smooth(60)
    g:stamp(crate, 5, 0, 5, 1, {color, 0xffffff}, 0, 12)
    g:stamp(crate, 7, 0, 5, 2, {0x808080, color})
    g:stamp(stack, 9, 0, 5, 3, {color, 0x404040})
end

return function(color)
    local g, samples = Geometry.new(), {}
    for i = 1, 5 * 5 do
        samples[2 * i - 1], samples[2 * i] = math.sin(i) / 3, 0x10879e58
    end
    g:grid(-6, -6, 3, 5, samples, true)
    g:box(1, 2, 3, 4, 5, 6, color, 30)
    g:oval(0, 3, 0, 1, 2, 1, 8, 0x336699)
    local first = g:vertexCount()
    g:triangle(0, 0, 0, 1, 0, 0, 0, 1, 0, color)
    g:wallUV(first, 0, 0, 0, 2, 2)
    g:triangle(0, 0, 1, 1, 0, 1, 0, 1, 1, g:vertexColors(color, 0x112233, 0x445566))
    crates(g, color)
    tree(g, 40, 1, 4)
    tree(g, 41, -2, 5.5)
    return g
end
