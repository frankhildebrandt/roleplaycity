local M = require("games.linden.scenery.materials")
local soot = {M.soil+0x393631,M.wear+0x605641,M.concrete+0x6e6759}
local tide = {
    mill = {M.soil+0x49362a,M.wear+0x885738,M.concrete+0x7d604a},
    quay = {M.soil+0x383c37,M.wear+0x978f79,M.concrete+0x787c70},
    park = {M.soil+0x3a3b2b,M.wear+0x68643b,M.concrete+0x686b4e},
}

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
    k:tri(x,0.013,z+0.07, x+0.046,0.022,z-0.019, x,0.013,z-0.061,M.wear+0xa07a39)
    k:tri(x,0.013,z-0.061, x-0.038,0.033,z-0.014, x,0.013,z+0.07,M.wear+0x74522b)
end
