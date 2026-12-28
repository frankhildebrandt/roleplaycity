local Surfaces = require("games.linden.vehicles.surfaces")
local Body = require("games.linden.vehicles.transit.bodywork")
local sign = require("games.linden.vehicles.transit.signs")
local Freight = {}
local iron, metal, navy = 0x243138, 0xb5c2c2, 0x113c50
local face, quad = Body.face, Surfaces.quad

-- Use the same freighter silhouette on the flanks and the smaller rear stamp.
local function freighter(g, s, x, y, z, scale, paint, near)
    local function point(u, v, depth)
        if s then return {x+s*depth, y+v*scale, z-s*u*scale} end
        return {x+u*scale, y+v*scale, z+depth}
    end
    local function cargo(u, v, w, h, color)
        local p = point(u,v,0.006)
        face(g, p[1],p[2],p[3], w*scale,h*scale,color,s)
    end
    Body.disc(g, s, x,y,z, 0.536*scale, near and 20 or 10, 0xf3b24a)
    quad(g, point(-0.4,-0.314,0.01), point(0.37,-0.314,0.01),
            point(0.63,-0.101,0.01), point(-0.576,-0.138,0.01), navy)
    cargo(-0.317,-0.032, 0.195,0.235,navy)
    cargo(-0.064,-0.022, 0.24,0.199,paint)
    cargo(0.223,-0.022, 0.252,0.199,navy)
    if near then
        local p = point(-0.317,0.026,0.011)
        face(g, p[1],p[2],p[3], 0.126*scale,0.05*scale,0xffefc6,s)
        cargo(-0.064,0.144, 0.24,0.11,navy)
    end
end

local function livery(g, s, paint, level)
    local function point(u, y)
        return {s*1.128,y,1.08-s*u}
    end
    freighter(g, s, s*1.128,2.429,1.08+1.51*s, 1,paint,level == 0)
    sign(g, "BODDENGUT", s*1.13,2.36,1.08-s*0.634, 0.365,navy,s)
    local a, b, c
    for _, row in ipairs({{-2.223,1.78}, {-1.65,1.82}, {-1.23,1.91}, {-0.84,1.95},
                           {-0.36,1.9}, {0.4,1.71}, {1.0,1.66}, {1.54,1.69}, {2.223,1.85}}) do
        local p, q, r = point(row[1],1.491), point(row[1],row[2]-0.095), point(row[1],row[2])
        if a then
            quad(g, a,p,q,b,navy)
            quad(g, b,q,r,c,paint)
        end
        a, b, c = p, q, r
    end
end

local function doors(g, s, paint, near)
    g:box(s*0.52,2.14,3.456, 1.018,2.062,0.04,0xd7d8ca)
    face(g, s*0.518,1.207,3.484, 0.971,0.098,paint)
    g:box(s*0.303,2.136,3.498, 0.032,2.102,0.031,iron)
    if not near then return end
    g:box(s*0.303,2.136,3.512, 0.021,2.097,0.018,metal)
    for _, y in ipairs({1.365, 2.12, 2.923}) do
        g:box(s*0.98,y,3.488, 0.234,0.061,0.03,0x697a7a)
        g:box(s*1.06,y,3.509, 0.048,0.108,0.04,metal)
        g:box(s*0.303,y,3.511, 0.083,0.032,0.038,metal)
    end
    g:box(s*0.44,1.648,3.498, 0.27,0.153,0.042,iron)
    g:box(s*0.428,1.677,3.53, 0.297,0.049,0.045,metal)
    g:box(s*0.949,3.203,3.471, 0.142,0.052,0.042,0xd64230)
end

function Freight.box(g, paint, accent, level)
    Surfaces.shell(g, {
        {1.0,1.102,-1.23,3.43,0.05},
        {1.084,1.12,-1.245,3.446,0.057,iron},
        {3.183,1.12,-1.245,3.446,0.057,accent},
        {3.24,1.108,-1.235,3.44,0.06,metal},
        {3.26,1.06,-1.187,3.396,0.072,accent},
    }, iron)
    if level == 0 then
        freighter(g, nil, 0.663,2.606,3.482, 0.416,paint,true)
        sign(g, "BODDENGUT", 0.663,2.308,3.483, 0.074,navy)
        face(g, 0,2.139,3.454, 0.021,2.074,iron)
    end
    for s = -1, 1, 2 do
        livery(g, s, paint, level)
        doors(g, s, paint, level == 0)
        for _, z in ipairs({-1.153, 3.337}) do face(g, s*1.126,2.135,z, 0.057,2.105,metal,s) end
        face(g, s*1.124,1.138,1.08, 4.416,0.072,paint,s)
        if level == 0 then
            for _, z in ipairs({-1.085, 0.42, 1.932, 3.232}) do
                face(g, s*1.125,1.048,z, 0.115,0.048,0xe79826,s)
            end
        end
    end
end

function Freight.frame(g, spec, level)
    g:box(0,0.717,0.076, 0.88,0.532,6.608,iron)
    g:box(0,0.59,3.395, 2.106,0.328,0.198,iron)
    g:box(0,spec.plateY,3.479, 1.168,0.172,0.082,metal)
    for s = -1, 1, 2 do
        local x = s*spec.tailX
        Body.arch(g, spec, s, spec.axle, 1.077, 0.33, 1.005, iron, level)
        g:box(x,spec.tailY,3.498, 0.285,0.104,0.056,0xc7312b)
        g:box(s*0.803,0.592,0.075, 0.512,0.503,2.378,0x45535b)
        g:box(s*0.863,0.349,2.599, 0.431,0.267,0.042,iron)
        g:box(s*0.749,0.842,3.253, 0.106,0.331,0.196,iron)
        g:box(s*0.947,spec.tailY,3.501, 0.092,0.104,0.05,0xf29d38)
        g:box(s*1.061,0.424,0.062, 0.059,0.11,2.814,metal)
        if level == 0 then
            for a = -1, 1, 2 do
                g:box(s*0.784,0.678,spec.axle+a*0.515, 0.584,0.648,0.039,iron)
            end
            for _, z in ipairs({-0.971, 0.965}) do
                g:box(s*1.028,0.674,z, 0.056,0.536,0.071,iron)
            end
            g:box(s*1.062,0.721,0.062, 0.058,0.084,2.814,metal)
            g:box(s*1.076,0.424,0.062, 0.033,0.038,2.79,0x778588)
            g:box(s*0.817,0.956,0.364, 0.236,0.092,4.126,iron)
            g:box(s*0.788,0.532,3.495, 0.339,0.05,0.023,0xb7bdba)
        end
    end
end

return Freight
