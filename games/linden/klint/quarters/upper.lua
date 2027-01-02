local Bays = require("games.linden.klint.houses.bays")
local M = require("games.linden.scenery.materials")
local face = require("games.linden.scenery.traces.paint").face
local leaves = M.palette(M.leaves,{0x3f5a33,0x55703d,0x6b8045})
local clay = M.concrete+0x9a5a40
local Upper = {}

-- Middle of a window above the shops of a grid house, as the street wall places it. Floors and columns count from one.
function Upper.window(b,floor,col)
    local bays = Bays(b,b.w-0.24,b.h-0.39-4.12)
    return (col-(bays.count+1)/2)*bays.gap,4.12+(floor-0.5)*bays.step,bays.width,bays.height
end

-- Leaves rise over the rim of a long pot and hang down in front of it. Blossoms sit on every second tip.
function Upper.pot(k,x,y,z,w,bloom,color)
    k:box(x,y+0.11,z,w,0.22,0.24,color or clay)
    local n = math.max(3,math.floor(w/0.3))
    local step = w/n
    for i=1,n do
        local u = x+(i-(n+1)/2)*step
        local up,down = 0.24+(i*7)%5*0.05,0.06+(i*3)%4*0.06
        local leaf = leaves[i%3+1]
        k:tri(u-step*0.7,y+0.2,z+0.06,u+step*0.7,y+0.2,z+0.06,u+step*0.2,y+0.2+up,z+0.02,leaf)
        k:tri(u-step*0.6,y+0.24,z+0.13,u+step*0.1,y+0.16-down,z+0.16,u+step*0.6,y+0.24,z+0.13,leaves[(i+1)%3+1])
        if bloom and i%2==1 and k.detail==0 then face(k,u+step*0.2,y+0.12+up,z+0.05,0.1,0.1,bloom,45) end
    end
end

-- A shallow iron balcony. The front of bars stays a single plane, the deck is real.
function Upper.balcony(k,x,y,w,metal)
    local z,out = -0.12,0.72
    k:box(x,y,z+out/2,w,0.09,out,metal)
    for _,h in ipairs({0.16,0.96}) do face(k,x,y+h,z+out,w,0.05,metal) end
    local n = math.floor(w/(k.detail==0 and 0.27 or 0.45))
    for i=0,n do face(k,x+(i/n-0.5)*(w-0.04),y+0.5,z+out-0.005,0.03,0.96,metal) end
    for s=-1,1,2 do
        local side = k:at(x+s*w/2,0,z+out/2,s*90)
        face(side,0,y+0.96,0,out,0.05,metal)
        face(side,0,y+0.5,0,0.04,0.96,metal)
    end
end

-- Washing on a line between two irons. Both sides of the cloth can be seen from the windows around.
function Upper.washing(k,x,y,w,colors)
    local z = 0.62
    for s=-1,1,2 do k:rod(x+s*w/2,y,-0.1,x+s*w/2,y,z,0.018,M.iron+0x303739) end
    k:rod(x-w/2,y,z,x+w/2,y,z,0.01,0xd8d2c0)
    local n = #colors
    for i,color in ipairs(colors) do
        local u,wide,drop = x+(i-(n+1)/2)*w/n,w/n*0.72,0.5+(i*5)%4*0.15
        local a,b = u-wide/2,u+wide/2
        k:tri(a,y,z,a+0.03,y-drop,z,b,y,z,color) k:tri(b,y,z,a+0.03,y-drop,z,b-0.02,y-drop+0.04,z,color)
        k:tri(a,y,z,b,y,z,a+0.03,y-drop,z,color) k:tri(b,y,z,b-0.02,y-drop+0.04,z,a+0.03,y-drop,z,color)
    end
end

return Upper
