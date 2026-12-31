local pick = require("games.linden.tattoos.pick")
local Mouse = {}

-- Send real press, motion and release frames, including a one-button trackpad gesture.
local function frame(studio, x, y, press, held, shift, wheel)
    local original = input
    input = {
        pressed = function() return false end,
        position = function() return x,y end,
        clicked = function(button) return button == press end,
        mouse = function(button) return button == held end,
        wheel = function() return wheel or 0 end,
        down = function(k) return shift and k == key.shift end,
    }
    studio:control()
    input = original
    -- The pointer leaves the window again, so no handle covers the ink in the next picture.
    studio.hovered = nil
end

function Mouse.drag(studio, button, dx, dy, shift)
    local layer, count = studio.layer, #studio.history
    frame(studio, 360,395, button, button, shift)
    frame(studio, 360+dx,395+dy, nil, button, shift)
    frame(studio, 360+dx,395+dy)
    assert(studio.layer == layer and #studio.history == count and not studio.editor.drag)
end

function Mouse.press(studio, r, value)
    local x = value and r.x+10+value*(r.w-20) or r.cx
    frame(studio, x,r.cy, 0,0)
    frame(studio, x,r.cy)
end

function Mouse.click(studio, x, y)
    local before = studio.layer
    frame(studio, x,y, 0,0)
    assert(studio.layer == before)
    frame(studio, x+1,y+1)
    assert(studio.layer ~= before)
end

-- All contours must remain reachable with free camera controls alone.
function Mouse.turn(studio, render, dx, dy, pan, shift)
    studio:focus(11)
    Mouse.drag(studio, shift and 0 or 1, dx, dy, shift)
    Mouse.drag(studio, shift and 0 or 2, 0,pan)
    local view = studio.editor.preview
    assert(view.panY == pan and view.pitch == dy*0.006 and view.player.yaw == dx*0.01)
    render("orbit")
    frame(studio, 360,395, nil,nil,false,1.5)
end

function Mouse.zoom(studio, render)
    local view = studio.editor.preview
    Mouse.drag(studio,0,500,40)
    assert(view.panX == 500 and view.panY == 40)
    Mouse.drag(studio,2,-500,-40)
    assert(view.panX == 0 and view.panY == 0)
    local x,y = 416,408
    local face,u,v = pick(view,x,y)
    assert(face)
    frame(studio,x,y,nil,nil,false,3)
    render("magnified")
    local nextFace,a,b = pick(view,x,y)
    assert(view.magnification > 1 and face == nextFace and math.abs(u-a)+math.abs(v-b) <= 2)
    frame(studio,x,y,nil,nil,false,-3)
    render("returned")
    assert(math.abs(view.panX)+math.abs(view.panY) < 0.001)
end

return Mouse
