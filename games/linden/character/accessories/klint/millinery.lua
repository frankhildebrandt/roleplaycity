local loft = require("games.linden.character.accessories.hat_loft")
local bill = require("games.linden.character.accessories.hat_bill")
local sin, cos, pi, max = math.sin, math.cos, math.pi, math.max
local trim = require("games.linden.character.accessories.klint.trim")

-- Crown rows are height, half-width and depth. The last row closes at the pole.
-- Only the unsupported portion of a brim can curl, dip or ripple.
local function sew(cut)
    return function(mesh, far, cloth, shade, seam, accent)
        local rows = {{36, 70, 91}, {36, 93, 119, shade}}
        local function row(y, w, d, color)
            rows[#rows+1] = {y, w, d, color}
        end
        if cut.brim then
            local w, d = unpack(cut.brim)
            row(35, w-5, d-5, shade)
            row(36, w, d, seam)
            row(40, w, d, accent)
            row(41, w-6, d-6, seam)
            row(41, 96, 122, cloth)
        end
        local hem = cut.band or 62
        row(43, 96, 122, seam)
        row(hem-3, 95, 121, cut.sash or shade)
        row(hem, 95, 121, cut.binding or seam)
        row(hem+1, 93, 119, shade)
        for _, piece in ipairs(cut) do
            row(piece[1], piece[2], piece[3], piece[4] and seam or cloth)
        end

        local function shape(x, y, z, a)
            local u = max(0, y-hem)/(cut[#cut][1]-hem)
            local r = math.sqrt((x/96)^2 + (z/122)^2)
            local edge = y <= 41 and max(0, r-1) or 0
            local rise = y - z*.08 + edge*((cut.curl or 0)*sin(a)^2 + (cut.wave or 0)*cos(5*a))
            if cut.form then return cut.form(x, rise, z, a, u, edge) end
            return {x, rise, z}
        end
        local sampled = loft(mesh, rows, far, shape, far and 32 or 80)
        if cut.peak then bill(mesh, far, cut.peak, cloth, seam, shade, accent) end
        if cut.trim then cut.trim(mesh, far, cloth, shade, seam, accent) end
        if far or not cut.gores then return end
        for i = 1, cut.gores do
            local a, last = (i-.5)*2*pi/cut.gores
            for _, p in ipairs(sampled) do
                local y, w, d = unpack(p)
                if y > hem then
                    local point = shape(w*sin(a), y, -d*cos(a), a)
                    if last then mesh:tube(last, point, 1.15, seam, nil, 4) end
                    last = point
                end
            end
        end
    end
end

local function pleats(count, depth, twist)
    return function(x, y, z, a, u)
        local fullness = 1+depth*sin(u*pi)*cos(count*a+twist*u)
        return {x*fullness, y, z*fullness}
    end
end

local function lean(dx, dz)
    return function(x, y, z, a, u)
        return {x+dx*u*u, y, z+dz*u*u}
    end
end

local wine, ink, brass = 0x512335, 0x182338, 0xe7bd74
return {
    [50] = sew({brim={127,153}, curl=39, sash=ink, binding=brass, trim=trim.pin,
        form=function(x,y,z,a,u) return {x, y-17*u^4*max(0,1-(x/31)^2), z} end,
        {106,88,111}, {147,78,97}, {162,63,79}, {166,41,58}, {165,0,0}}),
    [51] = sew({band=54, trim=trim.buckle, form=lean(-9,3),
        {96,97,121}, {130,94,115}, {137,89,110,true}, {142,75,93}, {147,0,0}}),
    [52] = sew({brim={161,181}, curl=46, trim=trim.flower, sash=wine,
        form=function(x,y,z,a,u,edge) return {x, y+x*.29*edge, z} end,
        {104,88,113}, {133,68,85}, {147,35,49}, {150,0,0}}),
    [53] = sew({band=50, trim=trim.pearls, form=pleats(9,.067,5),
        {69,101,128}, {93,108,132}, {129,92,111}, {148,63,81}, {161,0,0}}),
    [54] = sew({gores=6, trim=trim.comb, binding=0xff4b87,
        {85,91,114}, {111,80,100}, {135,57,74}, {148,24,31}, {150,0,0}}),
    [55] = sew({band=71, trim=trim.diamonds, form=pleats(8,.095,0), sash=ink,
        {95,100,123}, {126,88,102}, {144,67,81,true}, {153,0,0}}),
    [56] = sew({peak={width=79,reach=72,rise=5,drop=2,reverse=true}, gores=5, trim=trim.slot,
        {91,96,123}, {126,81,99}, {141,56,71}, {146,0,0}}),
    [57] = sew({band=74, trim=trim.knots, form=pleats(16,.031,1),
        {96,96,119}, {129,86,99}, {155,56,66}, {161,0,0}}),
    [58] = sew({brim={146,164}, wave=9, trim=trim.rings, gores=4,
        form=function(x,y,z,a,u,edge) return {x, y-edge*31, z} end,
        {105,91,114}, {140,82,102}, {146,72,91,true}, {149,0,0}}),
    [59] = sew({band=53, form=lean(34,-8), trim=trim.stem, gores=8,
        {70,115,138}, {87,123,143}, {118,108,126}, {137,73,91}, {148,0,0}}),
    [60] = sew({band=70, trim=trim.braid, form=pleats(20,.028,2),
        {95,94,116}, {132,79,99}, {161,52,61}, {174,32,41}, {177,0,0}}),
    [61] = sew({trim=trim.ears, form=lean(0,15), gores=4,
        {84,100,124}, {111,91,111}, {141,64,76}, {156,0,0}}),
    [62] = sew({peak={width=72,reach=48,rise=10,drop=18}, trim=trim.bolts, gores=7, band=50,
        {78,92,119}, {103,82,106}, {121,69,87}, {142,32,41}, {148,0,0}}),
    [63] = sew({band=53, trim=trim.vents, sash=ink,
        form=function(x,y,z,a,u) return {x, y, z+70*max(0,-cos(a))^4*sin(pi*u)} end,
        {78,106,131}, {119,95,118}, {143,71,91}, {162,0,0}}),
    [64] = sew({peak={width=88,reach=62,rise=0,drop=4,square=.79}, trim=trim.guard, band=57,
        {79,99,124}, {113,94,116}, {138,74,95,true}, {150,46,57}, {151,0,0}}),
    [65] = sew({brim={120,153}, curl=18, trim=trim.tape, gores=6,
        form=function(x,y,z,a,u,edge) return {x, y-edge*max(0,z)*.75, z+edge*max(0,z)} end,
        {89,96,120}, {119,82,101}, {145,59,68}, {151,0,0}}),
    [66] = sew({brim={181,168}, trim=trim.rosette, binding=brass,
        form=function(x,y,z,a,u,edge) return {x, y+edge*math.abs(cos(a))*206, z} end,
        {116,89,113}, {153,68,85}, {161,0,0}}),
    [67] = sew({brim={149,171}, curl=75, sash=wine, trim=trim.bow,
        {103,95,117}, {133,82,101}, {152,57,70}, {161,34,41}, {164,0,0}}),
    [68] = sew({band=82, trim=trim.buttons, gores=3, form=lean(-15,27),
        {103,98,120}, {141,91,108}, {165,71,89,true}, {170,0,0}}),
    [69] = sew({brim={199,212}, wave=21, curl=10, trim=trim.silk,
        {101,86,111}, {132,66,85}, {143,38,53}, {148,0,0}}),
    [70] = sew({trim=trim.tails, form=pleats(5,.048,3), band=57,
        {78,97,126}, {113,84,108}, {135,62,82}, {150,0,0}}),
    [71] = sew({brim={167,195}, trim=trim.shell, binding=ink, sash=brass,
        form=function(x,y,z,a,u,edge)
            local fan = 1+.065*edge*cos(16*a)
            return {x*fan, y, z*fan}
        end, {128,88,107}, {139,84,104,true}, {144,0,0}}),
    [72] = sew({trim=trim.spiral, form=lean(39,8),
        {98,93,114}, {141,73,86}, {177,48,57}, {214,24,31}, {239,0,0}}),
    [73] = sew({brim={141,168}, wave=16, trim=trim.rod, binding=brass,
        {94,85,110}, {95,128,150,true}, {126,87,104}, {151,60,78},
        {152,91,115,true}, {184,48,55}, {205,0,0}}),
}
