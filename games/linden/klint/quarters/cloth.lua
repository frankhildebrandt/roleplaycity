local Cloth = {}

-- Each section gives the outside height and depth, then the offset from lining to face.
-- The lining sinks one millimetre into its support and rolls back under the free hem.
local towel = {
    {0.009,-0.256,0.010,0}, {0.009,-0.001,0.010,0},
    {0.004,0.022,0.008,0.005}, {-0.014,0.041,0.004,0.008}, {-0.036,0.045,0,0.009},
    {-0.208,0.045,0,0.009}, {-0.226,0.045,0,0.009,true},
    {-0.244,0.045,0,0.009}, {-0.259,0.045,0,0.009,true}, {-0.281,0.045,0,0.009},
    {-0.295,0.041,-0.005,0.007}, {-0.302,0.034,-0.009,0.003},
}
local runner = {
    {-0.29,-0.064,0,-0.013}, {-0.044,-0.066,0,-0.013},
    {-0.014,-0.059,0.007,-0.011}, {0.006,-0.043,0.011,-0.007},
    {0.013,-0.024,0.014,0}, {0.013,0.064,0.014,0},
    {0.001,0.113,0.011,0.006}, {-0.029,0.149,0.007,0.011}, {-0.079,0.163,0,0.013},
    {-0.128,0.163,0,0.013}, {-0.165,0.163,0,0.013,true},
    {-0.805,0.163,0,0.013}, {-0.852,0.163,0,0.013,true}, {-0.931,0.163,0,0.013},
    {-0.948,0.159,-0.008,0.011}, {-0.959,0.149,-0.013,0.004},
}

-- Each lengthwise seam sets its own sag and pleat. Stripes share the cloth's vertices.
local linen = {
    {-0.125,0.017,-0.018}, {-0.094,-0.015,0.022}, {-0.069,-0.02,0.034,true},
    {0.003,-0.029,-0.022}, {0.075,0.022,0.047}, {0.125,0.01,-0.017},
}
local wool = {
    {-0.57,0.026,-0.009}, {-0.504,-0.012,0.03}, {-0.443,0,0,true},
    {0.443,0,0}, {0.504,0.018,0.026,true}, {0.57,0.031,-0.007},
}

local function quad(k,a,b,c,d,tint)
    k:tri(a.x,a.y,a.z, b.x,b.y,b.z, c.x,c.y,c.z,tint)
    k:tri(a.x,a.y,a.z, c.x,c.y,c.z, d.x,d.y,d.z,tint)
end

-- Two rows suffice for a whole sweep, including the lining and the end caps.
local function row(seams)
    local f,b = {},{}
    for i,s in ipairs(seams) do f[i],b[i] = {x=s[1],y=0,z=0},{x=s[1],y=0,z=0} end
    return f,b
end

-- Sweep both faces, turning the edges in along the sides and at each end.
local function drape(k,profile,seams,cloth,thread,lean)
    local start = k.g.smooth and k.g:triangles()
    local front,back = row(seams)
    local f,b = row(seams)
    for j,r in ipairs(profile) do
        local drop = math.max(0,-r[1])
        for i,s in ipairs(seams) do
            local y,z = r[1]+drop*(s[2]+lean*s[1]),r[2]+drop*s[3]
            f[i].y,f[i].z,b[i].y,b[i].z = y,z,y-r[3],z-r[4]
            if i>1 then
                local tint = (s[4] or r[5]) and thread or cloth
                if j>1 then
                    quad(k,front[i-1],f[i-1],f[i],front[i],tint)
                    quad(k,back[i],b[i],b[i-1],back[i-1],tint)
                else
                    quad(k,f[i-1],f[i],b[i],b[i-1],tint)
                end
                if j==#profile then quad(k,f[i-1],b[i-1],b[i],f[i],tint) end
            end
        end
        if j>1 then
            local n = #f
            quad(k,front[1],back[1],b[1],f[1],cloth)
            quad(k,front[n],f[n],b[n],back[n],cloth)
        end
        front,back,f,b = f,b,front,back
    end
    if start then k.g:smooth(48,start) end
    return front
end

function Cloth.towel(k,cloth,thread,side)
    drape(k,towel,linen,cloth,thread,side*0.21)
end

-- Frayed ends follow the slope of the rolled hem, including the two raised pleats.
function Cloth.runner(k,cloth,thread,side)
    local bottom = drape(k,runner,wool,cloth,thread,side*0.033)
    for i=2,#bottom do
        local a,b = bottom[i-1],bottom[i]
        local count = math.ceil((b.x-a.x)/0.094)
        local dx,dy,dz = (b.x-a.x)/count,(b.y-a.y)/count,(b.z-a.z)/count
        for j=0,count-1 do
            local x,y,z = a.x+j*dx,a.y+j*dy,a.z+j*dz
            k:tri(x,y,z, x+dx*0.46,y-0.058-((i+j)%3)*0.022,z-0.012,
                x+dx*0.81,y+dy*0.81,z+dz*0.81,thread)
        end
    end
end

return Cloth
