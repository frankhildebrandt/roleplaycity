local Masks = require("games.linden.character.accessories.mask_layers")
local sin, cos, pi = math.sin, math.cos, math.pi
local canvas, cotton, fold = 0xfff5dc, 0xeadbbc, 0xb69b72
local meshwork, tape, honey = 0x4c4941, 0x513823, 0xe7a335

-- A low crown and a sprung brim hold the upper end of the veil away from glasses.
local function hat(mesh, far, centre)
    mesh:loft({
        {38, 72, 94}, {39, 93, 119, fold}, {37, 157, 168, cotton},
        {37, 163, 174, tape}, {40, 165, 176, honey}, {43, 163, 174, honey},
        {43, 158, 169, tape}, {44, 151, 162, canvas}, {45, 98, 124, canvas},
        {49, 97, 122, cotton}, {52, 97, 122, tape}, {69, 96, 120, honey},
        {72, 95, 119, tape}, {91, 91, 114, canvas}, {117, 82, 102, canvas},
        {132, 72, 86, cotton}, {140, 62, 74, canvas}, {144, 43, 51, canvas},
        {146, 19, 22, canvas}, {145, 0, 0, cotton},
    }, far and 22 or 52, function(x, y, z, a)
        local flare = math.max(0, math.sqrt((x/97)^2+(z/122)^2)-1)
        local gather = 1+0.009*sin(a*8)*math.max(0, math.min(1, (y-72)/45))
        return {x*gather, y-0.058*z+flare*(4*sin(3*a)-5), centre+z*gather}
    end)
    if far then return end
    for i = -1, 1 do
        local x, y = 12*i, 69+5*(i%2)
        mesh:tube({x, y, centre-115}, {x, y, centre-124}, 7.6, tape, nil, 6)
        mesh:tube({x, y, centre-124}, {x, y, centre-125}, 5.3, i == 0 and honey or canvas, nil, 6)
    end
end

-- Real openings between single-sided threads keep the face readable through one layer of gauze.
local function net(mesh, far, centre)
    local function point(a, t, lift)
        local bow = 2*sin(pi*t)
        local top = 37+9.7*cos(a)+2.4*sin(3*a)
        local y = top*(1-t) + (-118+10*(1-cos(a)))*t
        return {(156+bow+lift)*sin(a), y, centre-(167+bow+lift)*cos(a)}
    end
    local ends, steps = far and 36 or 104, far and 2 or 3
    for i = 1, ends do
        local a = 2*pi*(i+0.5)/ends
        local l, r = {}, {}
        for j = 0, steps do
            local t = j/steps
            local angle = a+0.045*sin(pi*t+4*a)
            local w = far and 0.008 or 0.0043
            l[j+1], r[j+1] = point(angle-w, t, 0), point(angle+w, t, 0)
        end
        mesh:strip(l, r, meshwork)
    end
    local picks, segments = far and 5 or 15, far and 24 or 52
    for j = 1, picks do
        local upper, lower = {}, {}
        for i = 0, segments do
            local a = 2*pi*i/segments
            local t = j/(picks+1)+0.01*sin(4*a+0.4*j)
            upper[i+1] = point(a, t, 0.45)
            lower[i+1] = point(a, t+(far and 0.015 or 0.008), 0.45)
        end
        mesh:strip(lower, upper, meshwork)
    end
    for sign = -1, 1, 2 do
        local l, r = {}, {}
        for i = 0, steps do
            l[i+1] = point(sign*1.83-0.028, i/steps, 1)
            r[i+1] = point(sign*1.83+0.028, i/steps, 1)
        end
        mesh:strip(l, r, tape)
    end
end

-- Gather the cotton skirt into the collar with wider folds towards the neck.
local function bib(mesh, far, centre, overall)
    mesh:loft({
        {-189, 71, 79}, {-187, 88, 98, cotton}, {-182, 91, 101, tape}, {-179, 91, 101, honey},
        {-176, 89, 99, fold}, {-171, 97, 107, cotton}, {-164, 99, 112, canvas},
        {-153, 111, 121, canvas}, {-141, 130, 137, canvas}, {-133, 144, 151, canvas},
        {-122, 156, 167, cotton}, {-119, 158, 169, tape}, {-115, 159, 170, honey},
        {-112, 158, 169, tape}, {-108, 153, 164, cotton}, {-111, 150, 161, fold},
    }, far and 20 or 80, function(x, y, z, a)
        local t = math.max(0, (-y-124)/65)
        local gather = math.min(t*2.7, math.max(0.35, (1-t)*4))
        local pleat = (sin(13*a+2*t)+0.48*sin(7*a-2*t))*gather
        local drape = 1+0.052*pleat
        local rear = (1-cos(a)) * 0.5
        local cuff = overall and math.min(1, t*2.35) or 0
        local sweep = drape * (1 + cuff * (0.28 - 0.065*t))
        local drop = t * (8+23*rear) * cuff
        return {x*sweep, y+rear*20-drop-5.8*pleat, centre+z*sweep+15*t+(16+38*rear)*cuff}
    end)
end

return function(mesh, look, far)
    local female = look.body == 2
    local scale = female and (look.profile == 2 and 0.92 or 0.97) or 1
    mesh:scale(scale+0.008*math.max(0, 5-look.shape), scale, scale)
    local centre = female and -45 or -54
    hat(mesh, far, centre)
    net(mesh, far, centre)
    bib(mesh, far, centre, Masks.highCollar(look))
end
