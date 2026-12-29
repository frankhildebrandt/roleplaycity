local charms = require("games.linden.character.accessories.lotfaden.charms")
local sin, cos = math.sin, math.cos
local honey = {0xdc6320, 0xf79826, 0xffc346, 0xb64417, 0xffb337, 0xf17e1c, 0xffdf7c}

-- Drill every irregular amber chip along the strand, even where it turns over the shoulder.
local function amber(mesh, a, b, step)
    local x, y, z = b[1]-a[1], b[2]-a[2], b[3]-a[3]
    local length = math.sqrt(x*x+y*y+z*z)
    local count = math.max(1, math.floor(.5 + length/6.4))
    local half = length/(2*count)
    local planar = math.sqrt(x*x+y*y)
    local u, v = y/planar, -x/planar
    for i = 1, count do
        local seed = step*5 + i
        local radius = 4.7 + math.max(0, -b[2]-156)*.073 + .7*sin(seed)
        local color = honey[seed%#honey+1]
        local function chip(across, along, out, angle)
            local w = across * (1 + .21*sin(seed+angle))
            local t = (half*(2*i-1) + along + .18*w*cos(seed))/length
            return {a[1]+x*t+u*w+v*z*out/length, a[2]+y*t+v*w-u*z*out/length, a[3]+z*t+planar*out/length}
        end
        mesh:loft({
            {-half, 0, 0}, {-.72*half, radius*.81, radius*.56, 0xffd66b},
            {0, radius, radius*.65, color}, {.8*half, radius*.74, radius*.48, color}, {half, 0, 0, 0xb04b18},
        }, 8, chip)
    end
end

local function ferrule(mesh, a, b, step)
    local function part(t)
        return {a[1]+t*(b[1]-a[1]), a[2]+t*(b[2]-a[2]), a[3]+t*(b[3]-a[3])}
    end
    mesh:tube(part(.29), part(.71), 3.8, 0xb2c7d7, nil, 12)
    mesh:tube(part(.42), part(.58), 4, step == 8 and 0x47eee4 or 0xf6458a, nil, 12)
end

-- Suspend the ornament from the last measured point on each side.
local styles = {
    [9] = {last = 12, radius = 1.5, color = 0x884227},
    [10] = {last = 12, radius = 2.8, color = 0x222334},
    [11] = {last = 10, radius = 1.65, color = 0xffbf4b},
    [12] = {last = 10, radius = 1.35, color = 0xffcd93},
}

local function strand(mesh, cut, route, sign, far)
    local style = styles[cut]
    local a = route[1]
    for step = 2, style.last do
        local x, y, z = unpack(route[step])
        local b = {sign*x, y, z}
        if cut == 9 and far then
            mesh:tube(a, b, 4.5 + math.max(0, -y-156)*.04, honey[step%#honey+1])
        else
            mesh:tube(a, b, style.radius, style.color, nil, far and 6 or 10)
        end
        if not far then
            if cut == 9 then
                amber(mesh, a, b, step*sign)
            elseif cut == 10 and (step == 8 or step == 10) then
                ferrule(mesh, a, b, step)
            elseif cut == 11 and step >= 7 then
                mesh:oval(b[1], y, z, 3.4, 3.4, 3.4, step%2 == 0 and 0xf99a21 or 0xffe6a4, 10)
            elseif cut == 12 then
                mesh:tube({a[1], a[2]-4, a[3]}, {b[1], y-4, z}, .95, 0xdc8759, nil, 8)
                mesh:oval(b[1], y-2, z, 2.2, 3.4, 2.2, 0xfff0d7, 8)
            end
        end
        a = b
    end
    return a
end

-- Trace the widest section between the nape and the shoulder before the strand turns forward.
local function nape(route, male, mass)
    route[1][3] = (male and 25 or 18.5) + 8*mass
    route[2][3] = (male and 22 or 16) + 8*mass
    route[3][1] = male and 63+11*mass or 49+9*mass
    if male then route[4][1] = 76+13*mass end
    table.insert(route, 4, {male and 77+14*mass or 54+10*mass, -135, -12})
end

-- Lean the rigid centrepiece against the sampled chest without stretching its circular details.
return function(mesh, look, route, depth, far, mass)
    local cut = look.neck
    nape(route, look.body == 1, mass)
    local left = strand(mesh, cut, route, -1, far)
    local right = strand(mesh, cut, route, 1, far)
    local slope = math.min(.9, math.max(.26, (depth[9]-depth[7])/35))
    local c = 1/math.sqrt(1+slope*slope)
    local function point(x, down, out)
        return {x, right[2]+c*(out*slope-down), right[3]-4-c*(down*slope+out)}
    end
    charms[cut](mesh, point, left, right, far)
end
