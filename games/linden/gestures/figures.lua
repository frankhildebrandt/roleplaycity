local line, circle = overlay.line, overlay.circle

local function limb(x, y, bx, by, cx, cy, width, color)
    line(x, y, bx, by, width, color)
    circle(bx, by, width / 2, color)
    line(bx, by, cx, cy, width, color)
    circle(cx, cy, width / 2, color)
end

-- The hip is fixed at (0, 2). The far arm and leg sit behind the torso.
local function torso(x, y, width, c)
    line(x, y, 0, 2, width, c)
    circle(x, y, width / 2, c)
    circle(0, 2, width / 2, c)
    circle(x + 1, y - width / 2 - 3.9, 3, c)
end

local function leg(x, y, foot, ground, c, width)
    limb(0, 2, x, y, foot, ground, width or 3.6, c)
    line(foot, ground, foot + 2.4, ground, 2.6, c)
end

local function natural(c, far)
    limb(1, -6, 4, -1, 8, 0, 3, far)
    leg(-3, 8, -9, 12, far)
    torso(1, -6, 6, c)
    limb(0, -6, -5, -2, -6, 3, 3, c)
    leg(5, 7, 7, 13, c)
end

local function casual(c, far)
    limb(-2, -5, 2, -1, 5, 3, 3, far)
    leg(-1, 9, -5, 13, far)
    torso(-2, -5, 6, c)
    limb(-3, -5, -8, 0, -3, 3, 3, c)
    leg(6, 7, 8, 13, c)
end

local function purposeful(c, far)
    limb(3, -6, 6, -1, 11, -5, 3, far)
    leg(-4, 8, -11, 11, far)
    torso(3, -6, 6, c)
    limb(2, -6, -5, -5, -9, -1, 3, c)
    leg(6, 6, 10, 13, c)
end

local function elegant(c, far)
    limb(0, -6.5, 4, -2, 8, -3, 2.6, far)
    leg(-2, 8, -6, 13, far, 3.1)
    torso(0, -6.5, 5, c)
    limb(-1, -6.5, -5, -2, -6, 4, 2.6, c)
    leg(4, 7, 9, 12, c, 3.1)
end

local function springy(c, far)
    limb(1, -6, 6, -4, 9, -9, 3, far)
    leg(-3, 8, -9, 8, far)
    torso(1, -6, 5.5, c)
    limb(-1, -6, -6, -3, -10, -5, 3, c)
    leg(6, 6, 4, 11, c)
    line(-1, 15, 9, 15, 1.8, far)
end

local function heavy(c, far)
    limb(2, -4, 8, 0, 9, 5, 3.8, far)
    leg(-3, 9, -8, 13, far, 4.5)
    torso(2, -4, 8.5, c)
    limb(0, -5, -7, -2, -8, 4, 3.8, c)
    leg(6, 7, 6, 13, c, 4.5)
end

-- Sit on a stool, seen from the side. The far leg stands on the floor.
local function seated(c, far)
    line(-7, 8, 1, 8, 2.4, far)
    line(-6, 9, -6, 14, 2, far)
    line(-4, -6, -4, 4, 6, c)
    circle(-4, -6, 3, c)
    circle(-4, 4, 3, c)
    circle(-3, -13, 3, c)
end

local function upright(c, far)
    seated(c, far)
    limb(-3, 4, 6, 4, 6, 13, 3.6, c)
    line(6, 13, 9, 13, 2.6, c)
end

local function crossed(c, far)
    seated(c, far)
    limb(-3, 5, 5, 6, 5, 13, 3.6, far)
    line(5, 13, 8, 13, 2.6, far)
    limb(-3, 4, 6, 1, 10, 8, 3.6, c)
    line(10, 8, 13, 7, 2.6, c)
end

-- Leave the choice open with both ways of sitting.
local function automatic(c, far)
    seated(c, far)
    limb(-3, 4, 6, 1, 10, 8, 3.6, far)
    limb(-3, 4, 6, 4, 6, 13, 3.6, c)
    line(6, 13, 9, 13, 2.6, c)
end

return {
    walk = {natural, casual, purposeful, elegant, springy, heavy},
    seat = {automatic, upright, crossed},
}
