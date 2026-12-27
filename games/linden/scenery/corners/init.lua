local Kit = require("games.linden.scenery.buildings.kit")
local Props = require("games.linden.scenery.corners.props")
local styles = {
    netzhof = require("games.linden.scenery.corners.netzhof"),
    schoepfwerk = require("games.linden.scenery.corners.schoepfwerk"),
    funkstelle = require("games.linden.scenery.corners.funkstelle"),
}
local Corners = {}

-- Use the same part origins as the collision plan in the local tile coordinate system.
function Corners.draw(g, cell, detail)
    local site = cell.corner
    if not site then return end
    local style = styles[site.id]
    local x, z = site.x - cell.x, site.z - cell.z
    local function frame(u, y, v)
        return Kit.new(g, {x = x + u, y = site.y + y, z = z + v, facing = 1}, detail)
    end
    local yard = frame(0, 0, 0)
    style.yard(yard, site)
    Props.sign(yard, style.sign)
    for _, p in ipairs(site.parts) do
        local draw = style[p.kind] or Props[p.kind]
        draw(frame(p.x, p.y, p.z), p, style)
    end
end

function Corners.label(fonts, cell)
    local site = cell.corner
    if not site then return end
    local s = styles[site.id].sign
    fonts.bold:sign(s.text, site.x + s.x, site.y + s.y, site.z + s.z + 0.11, 0.405, 0, s.ink, 0.05)
end

-- Fade the single practical light before the player reaches a tile boundary.
function Corners.lights(renderer, cell, player, climate)
    local site = cell.corner
    if not site or not climate or (climate.lamps or 0) <= 0 then return end
    local lamp = styles[site.id].lamp
    local x, z = site.x + lamp.x, site.z + lamp.z
    local distance = (x - player.x)^2 + (z - player.z)^2
    if distance >= 12^2 then return end
    local fade = math.min(1, (12^2 - distance) / (12^2 - 10^2))
    renderer:light(x, site.y + lamp.y, z, lamp.radius, lamp.color, lamp.power * climate.lamps * fade)
end

return Corners
