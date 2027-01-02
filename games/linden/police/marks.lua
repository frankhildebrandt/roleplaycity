-- Small signs over the world that only the police sees: traces on the ground and the person the menu is about.
local Levels = require("games.linden.levels")
local Marks = {}
local yellow, dark, mint = 0xffcf4a, 0x182a33, 0x91e2c6
local shapes = {}

function shapes.casing()
    overlay.rect(-2.6, -6, 5.2, 9.5, 1, dark)
    overlay.rect(-3.6, 4.2, 7.2, 2.4, 1, dark)
end

function shapes.blood()
    overlay.circle(0, 2.2, 4.3, dark)
    overlay.triangle(0, -7, -3.9, 0.8, 3.9, 0.8, dark)
end

-- A cut loop with both ends bent apart.
function shapes.tie()
    overlay.arc(0, 2.6, 6.2, 2.7, -62, 242, dark)
    for side = -1, 1, 2 do overlay.line(side * 2.2, -1.8, side * 6.4, -7.4, 2.7, dark) end
end

local function sign(kind, x, y, r)
    overlay.push(x, y, r / 16)
    overlay.triangle(0, 24, -7, 11, 7, 11, dark)
    overlay.circle(0, 0, 16, dark)
    overlay.circle(0, 0, 13.6, yellow)
    shapes[kind]()
    overlay.pop()
end

function Marks.draw(view)
    local police = view.inbox and view.inbox.police
    if not police or #police.traces == 0 or not view.renderer then return end
    local w, h = window.size()
    local world, list = Levels.view(view.world, view.me.state.floor), {}
    for _, trace in ipairs(police.traces) do
        local x, y, depth = view.renderer:project(trace.x, world:height(trace.x, trace.z) + 0.25, trace.z)
        if shapes[trace.kind] and depth > 0.3 and x > -20 and y > -20 and x < w + 20 and y < h + 20 then
            list[#list + 1] = {kind = trace.kind, x = x, y = y, depth = depth}
        end
    end
    table.sort(list, function(a, b) return a.depth > b.depth end)
    for _, p in ipairs(list) do sign(p.kind, p.x, p.y, math.max(7, math.min(15, 0.09 * h / p.depth))) end
end

-- An arrow over somebody's head.
function Marks.point(view, player)
    local avatar = view.avatars and view.avatars[player.id]
    local motion = avatar and avatar.motion
    if not motion or not view.renderer then return end
    local x, y, depth = view.renderer:project(motion.x, motion.ground + (motion.eyeY or 1.6) + 0.42, motion.z)
    if depth <= 0.3 then return end
    overlay.triangle(x, y + 3, x - 12, y - 14, x + 12, y - 14, dark)
    overlay.triangle(x, y - 1, x - 8, y - 12, x + 8, y - 12, mint)
end

return Marks
