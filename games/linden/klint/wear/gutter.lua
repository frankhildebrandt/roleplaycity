local M = require("games.linden.scenery.materials")
local soot = {M.soil+0x393631,M.wear+0x605641,M.concrete+0x6e6759}
local tide = {
    mill = {M.soil+0x49362a,M.wear+0x885738,M.concrete+0x7d604a},
    quay = {M.soil+0x383c37,M.wear+0x978f79,M.concrete+0x787c70},
    park = {M.soil+0x3a3b2b,M.wear+0x68643b,M.concrete+0x686b4e},
}
local autumn = M.palette(M.leaves,{
    {0x764421,0x985e2f,0xba7c37,0xd2994b},
    {0x614220,0x825929,0xa07a39,0xc0a354},
    {0x693b26,0x894a2d,0xa85830,0xc48443},
})

-- The stem and tip rest on the same iron bar. Two narrow facets lift the rib above the blade.
local function leaf(k,seed)
    local c = autumn[math.floor(seed/7)%#autumn+1]
    local width = 0.031+seed%5*0.003
    local curl = 0.016+seed%4*0.004
    local tip = 0.052+seed%6*0.003
    local h = 0.011+seed%3*0.002
    k:tri(0,0,-0.047, -0.003,h,0, 0,h+0.004,0,c[4])
    k:tri(-0.003,h,0, 0,0,tip, 0,h+0.004,0,c[4])
    k:tri(0,0,-0.047, 0,h+0.004,0, 0.003,h,0,c[3])
    k:tri(0,h+0.004,0, 0,0,tip, 0.003,h,0,c[3])
    k:tri(-0.003,h,0, 0,0,-0.047, -width,0.006,-0.028,c[2])
    k:tri(-0.003,h,0, -width,0.006,-0.028, -width*0.91,curl,0.006,c[1])
    k:tri(-0.003,h,0, -width*0.91,curl,0.006, -0.017,0.009,0.023,c[2])
    k:tri(-0.003,h,0, -0.017,0.009,0.023, 0,0,tip,c[1])
    k:tri(0.003,h,0, 0,0,tip, 0.022,curl*0.68,0.032,c[3])
    k:tri(0.003,h,0, 0.022,curl*0.68,0.032, width,0.004,-0.007,c[2])
    k:tri(0.003,h,0, width,0.004,-0.007, 0.024,0.012,-0.034,c[3])
    k:tri(0.003,h,0, 0.024,0.012,-0.034, 0,0,-0.047,c[2])
    k:tri(0,0,-0.047, 0.007,0.006,-0.077, -0.004,0.003,-0.057,c[1])
end

-- A receding waterline leaves a narrow rim outside the silt and a stain up the stone.
local function bank(k,a,b,d,e,h,g,c)
    if b<a then a,b,d,e,h,g=b,a,e,d,g,h end
    local y,z = 0.004,-0.004
    k:tri(a,y,-d, a,y,z, b,y,z,c[1])
    k:tri(a,y,-d, b,y,z, b,y,-e,c[1])
    k:tri(a,y,-d-0.022, a,y,-d, b,y,-e,c[2])
    k:tri(a,y,-d-0.022, b,y,-e, b,y,-e-0.022,c[2])
    k:tri(a,y,z, a,h,z, b,g,z,c[3])
    k:tri(a,y,z, b,g,z, b,y,z,c[3])
end

-- Local zero is the kerb beside the grate in streets.lua. The folded leaf rests on one bar.
return function(k,side,seed,style)
    if (style=="luxury" or style=="finance") and seed%3~=0 then return end
    local c = tide[style] or soot
    local a = side*0.52
    local length = side*(0.78+seed%8*0.07)
    local b,d = a+length*0.27,a+length*0.53
    local depth = 0.207+seed%5*0.019
    local rise = 0.024+seed%6*0.003
    bank(k,a,b,depth,0.116,0.021,rise,c)
    bank(k,b,d,0.116,depth*0.64,rise,0.014,c)
    bank(k,d,a+length,depth*0.64,0.012,0.014,0.006,c)
    if seed%3==1 then return end
    local x = (math.floor(seed/11)%9-4)*0.11
    local z = -0.15-seed%7*0.026
    leaf(k:at(x,0.013,z,(seed%13-6)*2.3),seed)
end
