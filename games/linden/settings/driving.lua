local Driving = {names = {"Optik", "Ausgewogen", "Performance"}}

-- What nobody misses while the road flies past.
local small = {"relief", "chipped", "fineShafts", "fineBloom", "mirrors", "penumbra"}
-- What still shows at speed, but takes its share of the graphics card.
local large = {"occlusion", "bounce", "sunrays", "windows", "billows", "raindrops"}

local function without(film, names)
    for _, name in ipairs(names) do film[name] = false end
end

-- The level that counts right now. On foot the picture always keeps its full quality.
function Driving.level(client, values)
    local session = client.session
    local me = session and session.players and session.players[session.id]
    return me and me.state and me.state.car and values.driving or 1
end

-- Lower the settings of a picture for the time at the wheel. Fewer pixels save the most by far. Terrain, models and textures stay as they are, so nothing
-- has to be built again when somebody gets in or out.
function Driving.ease(graphics, level)
    if level == 1 then return graphics end
    graphics.scale, graphics.rays, graphics.focus = math.min(graphics.scale, 0.77), math.min(graphics.rays, 1), 0
    without(graphics.film, small)
    if level == 2 then return graphics end
    graphics.scale, graphics.rays = 0.67, 0
    graphics.reflections, graphics.grass, graphics.heat, graphics.drift = false, false, false, false
    without(graphics.film, large)
    return graphics
end

return Driving
