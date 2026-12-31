local Layer = require("games.linden.tattoos.layer")
local Camera = require("games.linden.tattoos.camera")
local Pick = require("games.linden.tattoos.pick")
local Gizmo = {}
local red, green, gold, dark, paper = 0xff7a6b, 0x7fe08a, 0xffce5c, 0x10232b, 0xfff9eb
local arm, grip = 46, 11

local function clamp(n, low, high) return math.max(low, math.min(high, n)) end

-- Screen position of a stencil, its pixels per millimetre and how squarely the skin faces the camera.
local function project(view, design)
    if not design.face then return end
    return Pick.project(view, design.face, design.u, design.v)
end
Gizmo.project = project

-- Handles follow the drawn size but stay within reach on both a wrist star and a full sleeve.
local function handles(studio)
    local d = studio.design
    local at = project(studio.editor.preview, d)
    if not at or at.facing < 0.05 then return end
    local radius = clamp(d.size*at.scale/2, arm+24, 150)
    local turn = math.rad(d.angle-90)
    at.radius = radius
    at.list = {
        {kind="angle", tip=d.wrap and "Position ziehen" or "Drehen", x=at.x+radius*math.cos(turn), y=at.y+radius*math.sin(turn)},
        {kind="size", tip="Größe ziehen", x=at.x+radius*math.cos(turn+2.36), y=at.y+radius*math.sin(turn+2.36)},
        {kind="x", tip="Waagerecht schieben", x=at.x+arm, y=at.y},
        {kind="y", tip="Senkrecht schieben", x=at.x, y=at.y-arm},
        {kind="move", tip="Frei schieben", x=at.x, y=at.y},
    }
    return at
end

Gizmo.handles = handles

local function near(handle, x, y)
    return (handle.x-x)^2 + (handle.y-y)^2 <= grip^2
end

-- The selected stencil wins where handles and numbered pins overlap.
local function find(studio, x, y)
    local at = handles(studio)
    for _, handle in ipairs(at and at.list or {}) do
        if near(handle, x, y) then return handle, at end
    end
    for i = #studio.stencils, 1, -1 do
        local design = studio.stencils[i]
        local pin = design ~= studio.design and project(studio.editor.preview, design)
        if pin and pin.facing > 0.05 and near(pin, x, y) then return {kind="pin", index=i, tip="Schablone "..i.." wählen"} end
    end
end

function Gizmo.grab(studio, x, y)
    if input.down(key.shift) then return end
    local handle, at = find(studio, x, y)
    if not handle then return end
    if handle.kind == "pin" then return studio:select(handle.index) end
    local d = studio.design
    studio.grip = {kind=handle.kind, x=x, y=y, dx=at.x-x, dy=at.y-y, cx=at.x, cy=at.y, size=d.size, angle=d.angle}
    return true
end

-- One drag is one undo step. A press without motion is an ordinary click on the skin below.
function Gizmo.drag(studio, x, y)
    local g, d = studio.grip, studio.design
    if not g.moved and (x-g.x)^2 + (y-g.y)^2 > 9 then
        g.moved = true
        studio:remember()
    end
    if g.moved then
        if g.kind == "angle" then
            local turn = math.atan2(y-g.cy, x-g.cx) - math.atan2(g.y-g.cy, g.x-g.cx)
            studio:edit("angle", math.floor(g.angle+math.deg(turn)+0.5)%360, true)
        elseif g.kind == "size" then
            local ratio = math.sqrt(((x-g.cx)^2+(y-g.cy)^2) / math.max(1,(g.x-g.cx)^2+(g.y-g.cy)^2))
            studio:edit("size", clamp(math.floor(g.size*ratio+0.5), 12, Layer.maximum(d.motif)), true)
        else
            studio:place(g.kind == "y" and g.cx or x+g.dx, g.kind == "x" and g.cy or y+g.dy, true)
        end
    end
    if input.mouse(0) then return end
    studio.grip = nil
    if not g.moved then studio:place(g.x, g.y) end
end

-- Turn the figure once the skin tilts away, and keep the stencil under the same point of the screen.
local function follow(view, design, at, limit, x, y)
    if math.abs(at.turn) > limit then
        view.player.yaw = view.player.yaw + at.turn - (at.turn > 0 and limit or -limit)
    end
    local after = Pick.project(view, design.face, design.u, design.v, view.player.yaw)
    if not after then return end
    view.panX, view.panY = view.panX+x-after.x, view.panY+y-after.y
end

-- Step along the visible skin. A held key keeps its own target on the screen: a few folds of the
-- torso share one texture address, and starting from the stored anchor would step into them forever.
function Gizmo.nudge(studio, dx, dy, held)
    local view, d = studio.editor.preview, studio.design
    local at = project(view, d)
    if not at then return end
    if at.facing < 0.05 then return follow(view, d, at, 0, at.x, at.y) end
    if not held.moved then
        studio:remember()
        held.moved, held.x, held.y = true, at.x, at.y
    end
    local x, y = held.x+dx*at.scale, held.y+dy*at.scale
    if not studio:place(x, y, true) then return end
    local moved = project(view, d)
    -- At the edge the skin moves below the stencil, not the stencil across the screen.
    if moved and math.abs(moved.turn) > 0.8 then return follow(view, d, moved, 0.8, held.x, held.y) end
    -- Scroll along before the stencil disappears below the panel or the edge of the window.
    local l = studio:layout()
    held.x, held.y = clamp(x, 100, l.stage-100), clamp(y, 100, l.previewBottom)
    view.panX, view.panY = view.panX+held.x-x, view.panY+held.y-y
end

-- Bring a stencil chosen from the list into view.
function Gizmo.show(view, design)
    local at, w, h = project(view, design), window.size()
    if not at then return end
    local stage = require("games.linden.tattoos.layout").new().stage
    local inside = at.x > 70 and at.x < stage-70 and at.y > 70 and at.y < h-120
    if at.facing > 0.35 and inside then return end
    follow(view, design, at, 0, inside and at.x or stage/2, inside and at.y or h/2)
end

local function knob(x, y, size, color, hot)
    overlay.circle(x, y, size+2, dark)
    overlay.circle(x, y, hot and size+1.5 or size, color)
end

-- Hidden while the pointer rests on the panel, so the finished ink stays visible there.
function Gizmo.draw(studio, fonts, accent, label)
    if not studio.hovered or studio.catalogue or studio.clinic then return end
    local mx, my = input.position()
    local view, hot = studio.editor.preview, not studio.grip and find(studio, mx, my)
    for i, design in ipairs(studio.stencils) do
        local pin = design ~= studio.design and project(view, design)
        if pin and pin.facing > 0.05 then
            local on = hot and hot.index == i
            overlay.circle(pin.x, pin.y, on and 13 or 11, on and accent or 0xe4122931)
            label(fonts.bold, tostring(i), pin.x, pin.y, 13, on and dark or paper, 20, "center")
        end
    end
    local at = handles(studio)
    if not at then return hot and hot.tip end
    local kind = studio.grip and studio.grip.kind or hot and hot.kind
    local ring = kind == "angle" and gold or accent
    overlay.arc(at.x, at.y, at.radius+1.5, 3.5, 0, 360, 0x70102329)
    overlay.arc(at.x, at.y, at.radius+0.75, 1.5, 0, 360, ring)
    local turn, size, right, up = unpack(at.list)
    for _, axis in ipairs({{right, red, 1, 0}, {up, green, 0, -1}}) do
        local tip, color, x, y = unpack(axis)
        overlay.line(at.x+x*10, at.y+y*10, tip.x, tip.y, 5, 0x90102329)
        overlay.line(at.x+x*10, at.y+y*10, tip.x, tip.y, 2.5, color)
        local s = kind == tip.kind and 9 or 7
        overlay.triangle(tip.x+x*s-y*s, tip.y+y*s+x*s, tip.x+x*s+y*s, tip.y+y*s-x*s, tip.x+x*s*2.2, tip.y+y*s*2.2, color)
    end
    knob(turn.x, turn.y, 7, gold, kind == "angle")
    overlay.rect(size.x-8, size.y-8, 16, 16, 3, dark)
    overlay.rect(size.x-6, size.y-6, 12, 12, 2, kind == "size" and gold or paper)
    knob(at.x, at.y, 7, accent, kind == "move")
    if studio.grip then
        if kind == "angle" then return ("%d°"):format(studio.design.angle) end
        if kind == "size" then return ("%d mm"):format(studio.design.size) end
    end
    return hot and hot.tip
end

return Gizmo
