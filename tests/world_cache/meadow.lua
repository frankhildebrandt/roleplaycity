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
    tree(g, 40, 1, 4)
    tree(g, 41, -2, 5.5)
    return g
end
