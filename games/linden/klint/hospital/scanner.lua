local M = require("games.linden.scenery.materials")
local Scanner = {}
local shell,trim,dark,steel = 0xe9e9e1,0x1b666b,0x293236,0xa2a8a6
local sides,centre,bore = 28,1.27,0.46

-- A rounded square, so the housing stands flat on its plinth.
local function rim(i)
    local a = i*2*math.pi/sides
    local c,s = math.cos(a),math.sin(a)
    local r = 1/(math.abs(c)^5+math.abs(s)^5)^0.2
    return c,s,1.18*r*c,centre+1.08*r*s
end

-- The flared bore stays open for the sliding table. Both faces and the cowl share every corner.
function Scanner.gantry(k)
    for i=0,sides-1 do
        local c,s,x,y = rim(i)
        local d,t,u,v = rim(i+1)
        for side=-1,1,2 do
            local z,lip = side*0.46,side*0.3
            local function quad(a1,b1,c1,a2,b2,c2,a3,b3,c3,a4,b4,c4,color)
                if side>0 then
                    k:tri(a1,b1,c1,a2,b2,c2,a3,b3,c3,color)
                    k:tri(a1,b1,c1,a3,b3,c3,a4,b4,c4,color)
                else
                    k:tri(a1,b1,c1,a3,b3,c3,a2,b2,c2,color)
                    k:tri(a1,b1,c1,a4,b4,c4,a3,b3,c3,color)
                end
            end
            local function ring(r,w,q,e,color)
                quad(r*c,centre+r*s,w, q*c,centre+q*s,e, q*d,centre+q*t,e, r*d,centre+r*t,w,color)
            end
            quad(0.66*c,centre+0.66*s,z, x,y,z*0.86, u,v,z*0.86, 0.66*d,centre+0.66*t,z,shell)
            ring(0.62,z+side*0.004,0.66,z,0x014bd3dc)
            ring(bore,lip,0.62,z+side*0.004,shell)
        end
        k:tri(x,y,0.396, x,y,-0.396, u,v,-0.396,shell)
        k:tri(x,y,0.396, u,v,-0.396, u,v,0.396,shell)
        k:tri(bore*c,centre+bore*s,0.3, bore*d,centre+bore*t,-0.3, bore*c,centre+bore*s,-0.3,dark)
        k:tri(bore*c,centre+bore*s,0.3, bore*d,centre+bore*t,0.3, bore*d,centre+bore*t,-0.3,dark)
    end
    k:box(0,0.09,0,2.1,0.18,0.8,trim)
    for s=-1,1,2 do
        k:box(s*0.9,1.2,0.43,0.17,0.3,0.02,dark)
        k:box(s*0.9,1.28,0.443,0.13,0.07,0.006,0x0170d9c5)
        if k.detail==0 then
            for i=0,2 do k:box(s*0.9,1.2-i*0.045,0.444,0.1,0.022,0.008,i==2 and 0xd9503d or steel) end
        end
    end
    k:box(0,2.16,0.43,0.52,0.13,0.03,dark)
    k:box(0,2.16,0.447,0.42,0.05,0.004,0x0196e0b2)
end

-- Ceiling crane with telescoping column, tube head and the light field of its collimator.
function Scanner.tube(k)
    for s=-1,1,2 do k:box(0,3.86,s*0.62,5.6,0.09,0.11,steel) end
    k:box(0.2,3.8,0,0.5,0.06,1.5,shell)
    for i=0,3 do k:box(0.2,3.62-i*0.33,0,0.3-i*0.045,0.36,0.3-i*0.045,i%2==0 and shell or steel) end
    k:rod(-0.16,2.34,0,0.58,2.34,0,0.15,shell,14)
    for s=-1,1,2 do k:rod(0.21+s*0.38,2.34,0,0.21+s*0.43,2.34,0,0.12,trim,12) end
    k:box(0.2,2.12,0,0.27,0.2,0.27,dark)
    k:box(0.2,2.015,0,0.16,0.012,0.16,0x01fff3c4)
    k:box(0.2,2.34,0.26,0.44,0.28,0.05,dark)
    k:box(0.2,2.37,0.288,0.26,0.13,0.006,0x0170c6d5)
    k:rod(-0.1,2.26,0.31,0.5,2.26,0.31,0.014,steel,6)
end

-- The upright detector for chest films.
function Scanner.bucky(k)
    k:box(0,1.3,0.06,0.13,2.6,0.1,steel)
    k:box(0,1.38,0.19,0.5,0.56,0.14,shell)
    k:box(0,1.38,0.263,0.43,0.46,0.008,dark)
    for s=-1,1,2 do
        k:box(0,1.38,0.269,s>0 and 0.43 or 0.006,s>0 and 0.006 or 0.46,0.004,0xe6e6de)
        k:rod(s*0.28,1.24,0.2,s*0.28,1.52,0.2,0.014,steel,6)
    end
end

-- Lead glass above a clad wall. The operator stands behind it with the console.
function Scanner.booth(b,x,z)
    b:solid(x,1.05,z,2.6,2.1,0.14)
    b:box(x,0.5,z,2.6,1,0.14,0xd9dcd3)
    b:box(x,0.07,z,2.62,0.14,0.16,trim)
    b:box(x,1.55,z,2.44,1.02,0.03,M.pane+0xd7e3c9)
    for s=-1,1,2 do b:box(x+s*1.26,1.55,z,0.08,1.1,0.14,steel) end
    b:box(x,2.09,z,2.6,0.07,0.14,steel)
    b:box(x,1.01,z,2.62,0.05,0.18,steel)
    b:wall(x,0.84,z+0.42,2.3,0.05,0.66,0xa9b0a8)
    for s=-1,1,2 do b:box(x+s*1.1,0.41,z+0.42,0.04,0.82,0.6,steel) end
    b:prop("krankenhaus_bildschirm_en",x-0.5,z+0.32,0,0.866)
    b:prop("krankenhaus_bildschirm_en",x+0.16,z+0.32,0,0.866)
    b:prop("krankenhaus_tastatur_en",x-0.18,z+0.58,0,0.866)
    b:prop("krankenhaus_klemmbrett_en",x+0.75,z+0.46,12,0.866)
end

return Scanner
