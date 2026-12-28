local Plan = require("games.linden.walkways.plan")
local Rail = {}

-- Full runs and landings share a post at each joint. The handrail follows the angle of the treads.
function Rail.side(k, p, x, y, z, w, h, d, rise)
    local climb = rise or 0
    local length, pitch = math.sqrt(d*d + climb*climb), -math.atan(climb/d)
    local bottom = y - h/2
    local function strip(up, width, thickness, color)
        k:box(x, bottom + up, z, width, thickness, length, color, 0, pitch)
    end
    strip(1.04, 0.11, 0.08, p.cap)
    strip(0.08, 0.074, 0.15, p.trim)
    if climb ~= 0 then
        strip(-0.11, 0.145, 0.27, p.frame)
        if k.detail == 0 then strip(-0.215, 0.17, 0.045, p.trim) end
    end
    if k.detail > 1 then return end
    if not p.timber then strip(0.54, 0.05, 0.05, p.cap) end
    local count = math.ceil(d/1.53)
    for i = 0, count - 1 do
        local t = i/count - 0.5
        local v, level = z + d*t, bottom + climb*t
        local width = p.timber and 0.105 or 0.072
        k:box(x, level + 0.51, v, width, 1.09, width, p.paint)
        if k.detail == 0 then
            k:box(x, level + 0.11, v, 0.126, 0.22, 0.125, p.frame)
            if p.timber then
                k:box(x, level + 1.09, v, 0.143, 0.067, 0.145, p.paint)
                for side = -1, 1, 2 do
                    local mid = level + 0.584
                    k:tube(x, mid + side*0.40, v, x, mid + climb/count - side*0.40,
                        v + d/count, 0.045, 0.045, 4, p.paint)
                end
            else
                k:box(x, level + 0.93, v, 0.078, 0.12, 0.078, p.trim)
            end
        end
    end
end

function Rail.endGuard(k, p, x, y, z, w)
    k:box(x, y + 0.5, z, w, 0.08, 0.11, p.cap)
    k:box(x, y - 0.46, z, w, 0.15, 0.08, p.trim)
    if k.detail > 1 then return end
    k:box(x, y, z, w, 0.064, 0.064, p.paint)
    for side = -1, 1, 2 do k:box(x + side*w/2, y, z, 0.1, 1.08, 0.1, p.paint) end
end

function Rail.stile(k, p, x, z, w, h, d)
    local low = h - 1.11
    k:box(x, low/2, z, w, low, d, p.ladder)
    k:tube(x, low, z, x, h - 0.015, z, 0.027, 0.027, 8, p.mark)
    k:tube(x, h - 0.04, -0.34, x, h - 0.22, 0, 0.027, 0.027, 8, p.mark)
end

-- Keep the rungs clear of the end beam. The uprights continue above it for the last hand transfer.
function Rail.ladder(k, p, site)
    local h, v = site.height, Plan.ladder
    if k.detail > 1 then return end
    for i = 1, site.rungs do
        local y = i*Plan.pitch
        local accent = i == 1 or i == site.rungs
        k:tube(-Plan.grip, y, v, Plan.grip, y, v, 0.022, 0.022, k.detail == 0 and 8 or 4,
            accent and p.mark or 0xb6b8ad)
        if k.detail == 0 then
            for side = -1, 1, 2 do
                local x = side*Plan.grip
                k:box(x, y, v + 0.041, 0.027, 0.027, 0.012, 0x4c5c58)
            end
        end
    end
    for side = -1, 1, 2 do
        local x = side*Plan.grip
        k:box(x, h - 0.14, 0, 0.083, 0.12, 0.42, p.frame)
        k:box(x, 0.055, v, 0.18, 0.11, 0.25, p.trim)
    end
end

return Rail
