local bevel = require("games.linden.scenery.city.bevel")
local P = require("games.linden.scenery.traces.paint")
local C = require("games.linden.scenery.traces.palette")
local glass = require("games.linden.scenery.materials").glass
local M = {}

-- A ten-hole harp beside its leather sleeve, with a folded steel cover over the comb.
function M.mundharmonika(k)
    bevel(k,-0.027,0.01,-0.029, 0.146,0.02,0.054,0x834c38,0.006,0.005,true)
    for i = 0, 8 do P.sheet(k,-0.09,0.021,-0.045+i*0.004, 0.001,0.0028,C.rope,-7) end
    k:tri(-0.079,0.021,-0.045, -0.073,0.021,-0.039, -0.038,0.021,-0.043,0xa57150)
    k:tri(0.046,0.007,-0.05, 0.046,0.007,-0.008, 0.084,0.003,-0.013,C.rust)
    k:tri(0.046,0.007,-0.05, 0.084,0.003,-0.013, 0.084,0.003,-0.044,C.rust)
    k:rod(0.073,0.004,-0.029, 0.0732,0.006,-0.029, 0.005,C.ochre,5)
    k:box(0.025,0.002,0.031, 0.124,0.004,0.04,C.zinc)
    k:box(0.025,0.008,0.031, 0.122,0.008,0.04,C.ochre)
    for i = 0, 9 do P.face(k,-0.025+i*0.011,0.008,0.052, 0.008,0.006,C.coal) end
    P.sheet(k,0.025,0.02,0.031, 0.122,0.024,C.tin)
    for s = -1, 1, 2 do
        local a, b = 0.025-0.061*s, 0.025+0.061*s
        local lip, seam = 0.031+0.02*s, 0.031+0.012*s
        k:tri(a,0.012,lip, b,0.012,lip, b,0.02,seam,C.zinc)
        k:tri(a,0.012,lip, b,0.02,seam, a,0.02,seam,C.zinc)
        k:tri(b,0.012,lip, b,0.012,0.031, b,0.02,seam,C.iron)
        k:tri(b,0.012,0.031, b,0.02,0.031-0.012*s, b,0.02,seam,C.iron)
        k:tri(b,0.012,0.031, b,0.012,0.031-0.02*s, b,0.02,0.031-0.012*s,C.iron)
        P.sheet(k,0.025+0.052*s,0.021,0.031, 0.005,0.005,C.iron,32)
    end
    P.sheet(k,0.019,0.021,0.03, 0.026,0.004,C.cream,17)
end

-- A partly spent book of matches carries the Kuttermond crescent and sail.
function M.streichholzbrief(k)
    local blue = 0x132d3f
    k:box(-0.012,0.0015,0, 0.059,0.003,0.112,C.paper)
    P.sheet(k,-0.012,0.004,-0.03, 0.059,0.052,blue)
    P.spot(k,-0.016,0.005,-0.031, 0.02,0.02,C.cream,{1,1,1,1,1,1,1,1,1,1})
    P.spot(k,-0.01,0.006,-0.034, 0.017,0.017,blue,{1,1,1,1,1,1,1,1,1,1})
    k:tri(-0.016,0.007,-0.044, -0.016,0.007,-0.02, 0.006,0.007,-0.02,C.yellow)
    k:box(-0.012,0.006,0.048, 0.059,0.006,0.016,blue)
    P.sheet(k,-0.012,0.01,0.048, 0.053,0.009,0x5c312a)
    P.sheet(k,-0.003,0.011,0.047, 0.015,0.002,C.paper,19)
    P.sheet(k,-0.014,0.01,0.042, 0.013,0.002,C.tin)
    for _, x in ipairs({-0.036,-0.029,-0.008,0.012}) do
        k:box(x,0.005,0.021, 0.005,0.004,0.038,C.cream)
        P.sheet(k,x,0.008,0.006, 0.006,0.008,C.red)
    end
    k:tri(-0.025,0.005,0.04, -0.019,0.005,0.04, -0.024,0.004,0.031,C.cream)
    k:rod(0.056,0.003,0.033, 0.035,0.003,0.001, 0.003,C.pine)
    k:tube(0.035,0.003,0.001, 0.032,0.004,-0.009, 0.003,0.004,4,C.coal)
end

-- Follow the outside, lip and inside down to the recessed floor or liquid.
local function vessel(k, x, z, sides, base, profile)
    local start = k.g.smooth and k.g:triangles()
    local c, s = 1, 0
    for i = 1, sides do
        local angle = i*2*math.pi/sides
        local u, v = math.cos(angle), math.sin(angle)
        local r, y = base, 0
        for _, band in ipairs(profile) do
            local radius, h, color = unpack(band)
            if radius > 0 then
                k:tri(x+r*c,y,z+r*s, x+radius*c,h,z+radius*s, x+radius*u,h,z+radius*v,color)
            end
            k:tri(x+r*c,y,z+r*s, x+radius*u,h,z+radius*v, x+r*u,y,z+r*v,color)
            r, y = radius, h
        end
        c, s = u, v
    end
    -- Blend around the ring while keeping the fold across its lip sharp.
    if start then k.g:smooth(360/sides+6,start) end
end

function M.aschenbecher(k)
    vessel(k,0,0,12,0.074,{
        {0.095,0.04,0x3f665e},{0.095,0.049,0x518a7d},{0.078,0.049,C.mint},
        {0.066,0.017,0x38615a},{0,0.017,0x4a4240},
    })
    P.spot(k,-0.025,0.018,-0.008, 0.029,0.023,0x8c8173,{1,0.77,1.14,0.6,1,0.82,1})
    P.spot(k,0.005,0.019,0.012, 0.019,0.013,0x716764,{1,0.63,1.25,0.72,1,0.4,1})
    P.spot(k,0.038,0.018,-0.021, 0.011,0.008,0x95887d,{1,1.3,1,0.82,1})
    k:rod(-0.035,0.023,-0.009, -0.003,0.023,-0.029, 0.005,C.cream)
    k:rod(-0.003,0.023,-0.029, 0.012,0.023,-0.038, 0.005,C.ochre)
    k:rod(0.021,0.022,-0.004, 0.017,0.022,0.023, 0.005,C.cream)
    k:rod(0.017,0.022,0.023, 0.015,0.022,0.037, 0.005,C.ochre)
    k:rod(-0.025,0.022,0.019, -0.011,0.022,0.028, 0.005,C.ochre)
    k:tube(-0.025,0.022,0.019, -0.031,0.021,0.016, 0.005,0.003,4,C.coal)
end

-- Crumpled foil folds back from the filters. The lid is still attached at the spine.
function M.kippenschachtel(k)
    bevel(k,0,0.013,0.006, 0.062,0.026,0.071,C.cream,0.0025,0.002)
    P.sheet(k,0,0.027,0.013, 0.056,0.051,0x85354a)
    P.sheet(k,0,0.028,0.011, 0.029,0.006,C.cream)
    P.sheet(k,0,0.002,-0.042, 0.057,0.025,C.paper)
    k:tri(-0.0285,0.002,-0.0545, 0.0285,0.002,-0.0545, 0.027,0.015,-0.073,0x85354a)
    k:tri(-0.0285,0.002,-0.0545, 0.027,0.015,-0.073, -0.038,0.012,-0.078,0x85354a)
    for i = -2, 1 do
        k:rod(i*0.012,0.015,-0.048-i%3*0.001, i*0.012,0.015,-0.0295, 0.005,C.ochre,6)
    end
    k:tri(-0.028,0.026,-0.027, -0.011,0.026,-0.027, -0.032,0.021,-0.048,C.tin)
    k:tri(0.002,0.026,-0.027, 0.028,0.026,-0.027, 0.023,0.023,-0.043,C.zinc)
    k:tri(0.023,0.023,-0.043, 0.028,0.026,-0.027, 0.031,0.016,-0.05,C.tin)
end

-- The lid rests open at a right angle. Two scratches cut through the enamel on the case.
function M.sturmfeuerzeug(k)
    bevel(k,0,0.009,0, 0.041,0.018,0.049,C.zinc,0.003,0.002)
    bevel(k,-0.0315,0.009,-0.045, 0.022,0.018,0.041,C.iron,0.003,0.002)
    k:post(-0.0205,0,-0.0245, 0.0035,0.018,C.copper,0.0035,4)
    k:box(0,0.009,-0.034, 0.019,0.014,0.019,C.tin)
    k:rod(-0.015,0.009,-0.031, -0.0095,0.009,-0.031, 0.0065,C.coal,6)
    for i = -1, 1 do P.sheet(k,0.005*i,0.017,-0.034, 0.003,0.003,C.iron) end
    P.sheet(k,0,0.019,0.002, 0.018,0.018,C.red,45)
    k:tri(-0.013,0.02,0.008, -0.012,0.02,0.01, 0.004,0.02,0.003,C.tin)
    k:tri(-0.007,0.02,0.012, -0.006,0.02,0.013, 0.002,0.02,0.008,C.tin)
end

-- Each die has a different roll. Opposite faces add up to seven even from behind the table.
local pips = {{-1,1},{1,-1},{-1,-1},{1,1},{-1,0},{1,0}}
local function die(k, x, z, top, turn)
    k:box(x,0.012,z, 0.024,0.024,0.024,C.cream,turn)
    local yaw = math.rad(turn)
    for j = 1, top do
        local d = (j-(top+1)/2)*0.006
        local u, v = d*math.cos(yaw), d*math.sin(yaw)
        P.sheet(k,x+u+v,0.025,z+u-v, 0.005,0.005,top == 1 and C.red or C.coal,turn+45)
    end
    for side = 0, 3 do
        local a = yaw+side*math.pi/2
        local c, s = math.cos(a), math.sin(a)
        local n = (top+1-side%2)%3+1
        if side > 1 then n = 7-n end
        local color = n == 1 and C.red or C.coal
        for j = 1, n do
            local px, py = unpack(pips[j])
            if j == n and n%2 == 1 then px, py = 0, 0 end
            local dx, y = px*0.006, 0.012+py*0.006
            local u, v = x+dx*c+0.013*s, z-dx*s+0.013*c
            local w, d = c*0.003, s*0.003
            k:tri(u-w,y,v+d, u,y-0.003,v, u+w,y,v-d,color)
            k:tri(u-w,y,v+d, u+w,y,v-d, u,y+0.003,v,color)
        end
    end
end

function M.wuerfelrunde(k)
    vessel(k,-0.033,0,10,0.043,{
        {0.051,0.086,0x764333},{0.052,0.096,0x5d3229},{0.046,0.096,C.copper},
        {0.039,0.008,0x492f26},{0,0.008,0x372b2a},
    })
    die(k,0.078,-0.025,1,11)
    die(k,0.047,0.006,2,-23)
    die(k,0.078,0.037,3,7)
end

-- A leaky glass left a broken ring and one more stroke on the tab.
function M.bierkranz(k)
    local x, z, r = 0.031, 0.044, 0.81
    for i, t in ipairs({0.91,0.82,0.89,0.94,0.81,0.84,0.93,0.77,0.85,0.92,0.87,0.91}) do
        local a = (i+2)*math.pi/8
        local u, v = 0.052*math.cos(a), 0.054*math.sin(a)
        k:tri(x,0.003,z, x*r,0.003,z*r, u*t,0.003,v*t,0xaa7744)
        k:tri(x,0.003,z, u*t,0.003,v*t, u,0.003,v,0xaa7744)
        x, z, r = u, v, t
    end
    P.spot(k,0.049,0.004,-0.019, 0.028,0.017,0x996c49,{0.7,1,1.3,1,1.16,0.8,1})
    P.spot(k,0.042,0.003,0.026, 0.009,0.005,0xb58045,{1,0.7,1,0.91,1})
    P.sheet(k,0.116,0.003,-0.01, 0.058,0.036,C.cream)
    k:tri(0.145,0.003,-0.028, 0.145,0.003,0.008, 0.16,0.01,0.008,C.paper)
    k:tri(0.145,0.003,-0.028, 0.16,0.01,0.008, 0.157,0.006,-0.026,C.paper)
    for i = 0, 3 do P.sheet(k,0.095+i*0.008,0.004,-0.01, 0.003,0.021,C.violet,8-i*3) end
    P.sheet(k,0.107,0.005,-0.01, 0.036,0.003,C.violet,-26)
    P.sheet(k,0.136,0.004,-0.011, 0.003,0.022,C.violet,11)
end

-- The label follows three facets of the amber bottle. The tumbler has a heavy foot.
function M.rumflasche(k)
    local amber = glass+0x804429
    vessel(k,-0.048,0,10,0.042,{
        {0.048,0.009,glass+0x452416},{0.048,0.165,glass+0x613326},
        {0.045,0.185,amber},{0.036,0.198,amber},{0.019,0.212,amber},{0.016,0.221,amber},
        {0.016,0.283,glass+0x683328},{0.02,0.287,C.copper},{0.02,0.3,C.ochre},
        {0.012,0.302,amber},{0.011,0.281,0x452414},{0,0.281,0x261d1e},
    })
    local x, z = -0.048+0.049*math.cos(math.pi/5), 0.049*math.sin(math.pi/5)
    for i = 2, 4 do
        local a = i*math.pi/5
        local u, v = -0.048+0.049*math.cos(a),0.049*math.sin(a)
        k:tri(x,0.035,z, x,0.129,z, u,0.129,v,0x231e2a)
        k:tri(x,0.035,z, u,0.129,v, u,0.035,v,0x231e2a)
        x, z = u, v
    end
    P.face(k,-0.048,0.081,0.048, 0.02,0.02,C.ochre,45)
    P.face(k,-0.048,0.081,0.049, 0.01,0.01,0x231e2a,45)
    P.face(k,-0.048,0.114,0.048, 0.027,0.005,C.cream,-3)
    vessel(k,0.081,0.013,9,0.029,{
        {0.033,0.006,glass+0x71624f},{0.033,0.014,glass+0xb8b7aa},{0.039,0.065,glass+0x998876},
        {0.035,0.065,C.tin},{0.033,0.045,glass+0x736658},{0,0.045,0x9a522a},
    })
    k:post(0.056,0,-0.069, 0.013,0.031,C.rope)
end

-- The splashed cap is upside down next to the can. Its colour matches the wet heart.
function M.spruehdose(k)
    local red = 0xcb334c
    vessel(k,0,0,10,0.037,{
        {0.037,0.007,C.zinc},{0.037,0.062,0x272331},{0.037,0.119,red},{0.037,0.178,0x272331},
        {0.018,0.2,C.zinc},{0,0.2,C.iron},
    })
    P.face(k,0,0.091,0.0365, 0.015,0.015,C.cream,45)
    k:post(0,0.2,0, 0.011,0.017,C.cream)
    P.face(k,0,0.21,0.012, 0.008,0.008,C.coal)
    vessel(k,0.093,0.031,8,0.04,{
        {0.04,0.058,red},{0.036,0.058,C.rose},{0.036,0.004,0x8c293f},{0,0.004,0x592734},
    })
    P.spot(k,0.084,0.005,0.028, 0.019,0.015,red,{1,0.58,1.21,1,0.8,0.5,1.14})
end

return M
