local Panels = require("games.linden.vehicles.utility.panels")
local Curves = require("games.linden.vehicles.utility.curves")
local Inserts = require("games.linden.vehicles.utility.inserts")
local Trim = {bumpers = require("games.linden.vehicles.utility.bumpers")}
local rubber, bright = 0x202c33, 0xc3c7c2

local function housing(g, side, x, y, z, paint)
    local c,s = math.cos(0.22), math.sin(0.22)
    local function ring(w, h, r, dy, depth)
        local points = Inserts.outline(w,h,r,2)
        for _, p in ipairs(points) do
            p[1],p[2],p[3] = x+p[1]*c-depth*s, y+p[2]+dy, z+depth*c+p[1]*s
        end
        return points
    end
    local function join(a, b, color)
        for i = 1, #a do
            local j = i%#a+1
            Panels.side(g, side, a[i],a[j],b[j],b[i], color)
        end
    end
    local front = ring(0.143,0.082,0.031,0.009,-0.064)
    local middle = ring(0.202,0.134,0.049,0,-0.009)
    local rim = ring(0.196,0.129,0.043,0,0.052)
    local glass = ring(0.168,0.103,0.032,0,0.053)
    Inserts.cap(g, side, front, paint, true)
    join(front, middle, paint)
    join(middle, rim, rubber)
    join(rim, glass, rubber)
    Inserts.cap(g, side, glass, 0x1596b3be, false)
    g:box(side*(x+0.026),y-0.01,z-0.063, 0.091,0.013,0.011, bright, -side*0.22)
end

function Trim.mirrors(g, car, level, paint, z)
    local x, y = car.halfWidth-0.115, car.seatY+1.052
    for s = -1, 1, 2 do
        if level == 2 then
            local w, base = car.halfWidth, car.stripeX-0.095
            local a,b = {base,y-0.114,z}, {base,y+0.049,z}
            local c,d = {w,y+0.049,z}, {w,y-0.049,z}
            Panels.side(g, s, a,b,c,d, rubber)
            Panels.side(g, s, d,c,b,a, rubber)
        else
            if level == 0 then housing(g, s, x, y, z, paint)
            else g:box(s*x,y,z, 0.194,0.127,0.107, rubber, -s*0.22) end
            g:tube(s*(x-0.166),y-0.088,z, s*(x-0.041),y-0.022,z, 0.039,0.028,4,rubber)
        end
    end
end

function Trim.handle(g, car, s, y, z, color)
    local x = car.stripeX
    Panels.line(g, s, x+0.002, rubber, y-0.006,z-0.097, y-0.006,z+0.097, 0.043)
    g:box(s*(x+0.013),y+0.005,z, 0.027,0.029,0.154, color)
end

function Trim.seam(g, car, side, bottom, top, windowX, windowY)
    local x = car.stripeX+0.0025
    Panels.line(g, side, x, rubber, car.sill+0.096,bottom, car.belt,top, 0.014)
    local function course(u, v)
        return {u,v,top-0.007}, {u,v,top+0.007}
    end
    local a,b = course(x, car.belt)
    for i = 1, car.shoulderSteps do
        local c,d = course(Curves.shoulder(car, x, windowX+0.0025, windowY, i/car.shoulderSteps))
        Panels.side(g, side, a,c,d,b, rubber)
        a,b = c,d
    end
end

return Trim
