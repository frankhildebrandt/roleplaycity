local Body = require("games.linden.vehicles.coachwork.body")
local quad = require("games.linden.vehicles.surfaces").quad
local mid = require("games.linden.vehicles.custom.colour").mid
local minivan = require("games.linden.vehicles.utility").minivan
local roadster = require("games.linden.vehicles.convertibles").roadster

-- Locate the leading edge and the usable run up to the cowl on each body family.
local function deck(s)
    if s.coach then
        local hull, lid = Body.hull(s), s.coach.bonnet
        local z = s.coach.front + 0.05
        return z, hull:deck(0, z)[2] - 0.015, lid.rear - z, hull:deck(0, lid.rear + 0.01)[2] + 0.013
    end
    if s.ridge then
        local z = s.frontZ+0.086
        return z, s.ridge+(s.estate and 0.047 or 0.012), s.cowl-z, s.sill
    end
    if s.bodyZ then
        local run = s == minivan and 0.53 or 1.07
        return -s.bodyZ, s.belt+0.021, run, s.belt+0.199
    end
    if s.roof then
        return s.frontZ, s.lightY+(s == roadster and 0.056 or 0.114), 1.12, s.seatY+0.935
    end
    return -1.935, 0.792, 0.95, 0.942
end

-- Crumple the leading lip first. The main buckle runs diagonally back towards the driver's side.
return function(g, s, stage, paint)
    local z, y, run, top = deck(s)
    local scale = stage == 3 and 1 or 0.56
    local shade = mid(paint, 0x121e23)
    local colors = {0x1d282c, 0x7d898a, paint, shade, paint, paint, paint}
    local previous
    local function rib(u, lift, peak, front)
        local x = s.stripeX*((stage == 3 and 0.82 or 0.54)*u + (stage == 3 and 0 or 0.17))
        local d = lift*scale
        local function point(t, h)
            return {-x, y+(top-y)*t+h, z+run*t}
        end
        local lip = 0.034-front*0.095*scale
        local row = {
            point(0.01, -0.093),
            point(lip, front*0.078*scale),
            point(lip+0.022, front*0.091*scale),
            point(peak-0.22, 0.053*d),
            point(peak-0.13, 0.096*d),
            point(peak, 0.241*d),
            point(peak+0.16, 0.092*d),
            point(0.91, -0.046),
        }
        if previous then
            for i, color in ipairs(colors) do
                quad(g, previous[i],row[i],row[i+1],previous[i+1], color)
            end
        end
        previous = row
    end
    rib(-1, -0.35, 0.47, -0.49)
    rib(-0.74, 0.29, 0.39, 0.18)
    rib(-0.42, 0.58, 0.47, 0.83)
    rib(-0.14, 0.49, 0.48, 0.37)
    rib(0.16, 0.9, 0.56, 1)
    rib(0.38, 1.14, 0.45, 0.69)
    rib(0.56, 0.68, 0.58, 0.46)
    rib(0.84, 0.29, 0.57, 0.11)
    rib(1, -0.4, 0.56, -0.47)
end
