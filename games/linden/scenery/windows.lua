-- Hangs clear glass in the windows of every house with an entrance and every listed storey. The models leave these
-- openings empty.
local openings = require("games.linden.scenery.openings")
local listed = require("games.linden.scenery.panes_by_hand")
local houses = require("games.linden.placements.eingangstueren")
local clear = require("games.linden.scenery.materials").pane + 0xf2f6f4
local thickness, reach = 0.012, 45
local Windows = {}
Windows.__index = Windows

function Windows.new()
    return setmetatable({meshes = {}}, Windows)
end

local function byHand(rows)
    local panes = {}
    for i, row in ipairs(rows) do
        local axis, depth, first, last, bottom, top = unpack(row)
        local turned, middle = axis == "z", (first + last) / 2
        panes[i] = {
            x = turned and depth or middle, z = turned and middle or depth, y = (bottom + top) / 2,
            w = last - first, h = top - bottom, turned = turned,
        }
    end
    return panes
end

-- The panes of a house in its own frame. Its colliders know the openings unless somebody listed them.
function Windows.panes(shape)
    local rows = listed[shape.id]
    return rows and byHand(rows) or openings(shape.colliders)
end

local function build(shape, scale)
    local g = Geometry.new()
    for _, pane in ipairs(Windows.panes(shape)) do
        local w, d = pane.w * scale, thickness
        if pane.turned then w, d = d, w end
        g:box(pane.x * scale, pane.y * scale, pane.z * scale, w, pane.h * scale, d, clear)
    end
    g:upload()
    return g
end

-- Farther away the mirror image is too faint to see.
function Windows:draw(renderer, camera, items)
    local eye = camera.eye
    for _, item in ipairs(items) do
        local limit = reach + item.radius
        if (houses[item.shape.id] or listed[item.shape.id]) and (item.cx - eye.x)^2 + (item.cz - eye.z)^2 < limit^2 then
            local key = item.shape.id .. item.scale
            self.meshes[key] = self.meshes[key] or build(item.shape, item.scale)
            renderer:draw(self.meshes[key], item.x, item.y, item.z, item.yaw, 0, 0)
        end
    end
end

return Windows
