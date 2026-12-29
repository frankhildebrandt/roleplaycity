-- The letters of a lit sign shine after dusk and spread their light. By day they look painted.
local shader = require("engine.client.shader")
local Picture = require("tests.picture")
window.open(560, 420, "Lit sign test", true)
window.limit(0)
local renderer = Renderer.new(256, shader)
assert(renderer:effects(shader("post.fs")))
if not window.backend then
    print("SKIP lit_signs | the reference renderer draws painted letters only")
    return
end
renderer:antialias(0)
renderer:film({hdr = true, bloom = true})
local font = require("engine.client.fonts").new().bold
local board = Geometry.new()
board:box(0, 1.5, -0.1, 8, 4, 0.1, 0x202428)
board:upload()

local function shot(lamps, glow)
    renderer:atmosphere(0.2, -0.6, 0.6, lamps, 0, 0, 0, 0)
    window.begin()
    renderer:beginEffects(0, 0, 2, 0, 1 / 60)
    renderer:begin(0, 1.5, 4, 0, 1.5, 0, 50, 0x000814, 0x040a18, 0, 7000)
    renderer:draw(board, 0, 0, 0, 0, 0, 0)
    renderer:submit()
    overlay.beginSigns(0, 1.5, 4, lamps)
    font:sign("III", 0, 1.5, 0, 1.2, 0, 0xe05a28, 0.3, glow)
    overlay.endSigns()
    renderer:finish()
    renderer:endEffects()
    return Picture.take()
end

local function light(picture)
    local sum = 0
    for i = 1, #picture.pixels, 4 do sum = sum + picture.pixels:byte(i) end
    return 4 * sum / #picture.pixels
end

local painted, day, lit = shot(1), shot(0, 3), shot(1, 3)
local around = {Picture.tone(painted, 0.5, 0.25)[1], Picture.tone(lit, 0.5, 0.25)[1]}
print(("lit signs: whole picture %.1f -> %.1f, board above the letters %.1f -> %.1f"):format(
    light(painted), light(lit), around[1], around[2]))
assert(day.pixels == shot(0).pixels, "The letters shine by day")
assert(light(lit) > 1.05 * light(painted), "The letters do not shine at night")
assert(around[2] > around[1] and around[2] < around[1] + 60, "The light does not spread gently")
print("PASS lit_signs")
