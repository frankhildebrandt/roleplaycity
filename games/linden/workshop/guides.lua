local Objects = require("engine.world.objects")
local Guides = {}
local green, red, blue, amber = 0xff4aefae, 0xfffb7461, 0xd683cfff, 0xfaffbf62

local function edge(a, b, tint)
    overlay.line3d(a.x, a.y, a.z, b.x, b.y, b.z, tint)
end

local function box(b, color, flat)
    local c, s, y = b.cos or 1, b.sin or 0, (b.y or 0) + 0.035
    local function point(x, z)
        return {x = b.x + x * c + z * s, y = y, z = b.z - x * s + z * c}
    end
    local w, d = b.w / 2, b.d / 2
    local corners = {point(-w,-d), point(w,-d), point(w,d), point(-w,d)}
    for i, a in ipairs(corners) do
        local other = corners[i % 4 + 1]
        edge(a, other, color)
        if not flat then
            local top = {x = a.x, z = a.z, y = a.y + b.h}
            edge(a, top, color)
            edge(top, {x = other.x, y = top.y, z = other.z}, color)
        end
    end
end

local function collisions(editor)
    local cx, cz = editor.camera.x, editor.camera.z
    local r = math.min(100, editor.camera.distance)
    local seen = {}
    editor.project.world.grid:visit(cx - r, cz - r, cx + r, cz + r, function(cell)
        for _, solid in ipairs(cell.solids) do
            if not seen[solid] and (not editor.moving or solid.object ~= editor.moving) then
                seen[solid] = true
                box(solid, solid.object and amber or 0x9b7acbff)
            end
        end
    end)
end

-- Render the editor guides after the scene. Hidden wall boxes stay readable through the facade.
function Guides.draw(editor)
    local view = editor.view
    local preview = editor.scene.objects.preview
    if not preview and not editor.hover and not view.hitboxes then return end
    overlay.depth(false)
    if view.hitboxes then collisions(editor) end
    if preview then
        local tint = view.valid and green or red
        local bounds = Objects.volume(preview, preview.shape.bounds)
        bounds.y = preview.y
        box(bounds, tint, true)
        local d = bounds.d / 2 + 1
        overlay.line3d(preview.x, preview.y + 0.1, preview.z,
                       preview.x + math.sin(preview.yaw) * d, preview.y + 0.1,
                       preview.z + math.cos(preview.yaw) * d, tint)
        if view.hitboxes or not view.valid then
            for _, localBox in ipairs(preview.shape.colliders) do box(Objects.volume(preview, localBox), tint) end
        end
    elseif editor.hover then
        box(Objects.volume(editor.hover, editor.hover.shape.bounds), blue)
    end
    overlay.depth(true)
end
return Guides
