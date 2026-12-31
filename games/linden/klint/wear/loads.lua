local M = require("games.linden.scenery.materials")
local Paint = require("games.linden.scenery.traces.paint")
local Loads = {}
local steel, strap = M.iron+0x373c39, M.iron+0x414844
-- Plain tints use the fine paint grain on waxed cloth. Only the bindings and shell take steel patina.
local pine, canvas = M.planks+0xb18a57, 0x345754
local boards = M.palette(M.planks,{0x8c633e,0x966d45,0xa37e51})

-- A curtain can open towards the crane or the central aisle, never into another box.
function Loads.opening(stack)
    if stack.count ~= 1 then return end
    if stack.x == 0 and math.abs(stack.z) == 12 then return stack.z > 0 and 180 or 0 end
    if stack.x == -6 and stack.z > 0 then return 90 end
    if stack.x == 9 and stack.z < 0 then return -90 end
end

-- The floor and lid close the profile at both ends.
local function vertical(k,x,z,u,v,lo,hi,color)
    k:tri(x,lo,z,u,lo,v,u,hi,v,color)
    k:tri(x,lo,z,u,hi,v,x,hi,z,color)
end

-- Three runners leave two clear 280 mm fork pockets between the boards.
local function skid(k,w,seed)
    k:box(0,0.011,-0.86,w,0.022,1.72,M.planks+0x684d34)
    k:box(0,0.132,-0.86,w,0.024,1.72,boards[seed%3+1])
    local function runner(a,b)
        local wood = M.planks+0x795737
        vertical(k,a,0,b,0,0.022,0.12,wood)
        vertical(k,b,0,b,-1.72,0.022,0.12,wood)
        vertical(k,b,-1.72,a,-1.72,0.022,0.12,wood)
        vertical(k,a,-1.72,a,0,0.022,0.12,wood)
    end
    runner(-w/2+0.026,-0.55)
    runner(-0.27,0.27)
    runner(0.55,w/2-0.026)
    for s=-1,1,2 do
        Paint.face(k,s*0.41,0.132,0.004,0.137,0.011,pine,3*s)
        Paint.sheet(k,s*0.41,-0.146,0.74,0.081,1.06+seed%3*0.12,M.concrete+0x918679,s*2)
    end
end

-- Follow the face, bevel and cap of the load with one continuous 46 mm steel band.
local function band(k,x,h,r)
    local top = 0.144+h
    local a,b = x-0.023,x+0.023
    local y,z = 0.144,-0.006-r
    local function bend(u,v)
        k:tri(a,y,z,b,y,z,b,u,v,strap)
        k:tri(a,y,z,b,u,v,a,u,v,strap)
        y,z = u,v
    end
    bend(0.144+r,-0.006)
    bend(top-r,-0.006)
    bend(top+0.004,-0.01-r)
    bend(top+0.004,-1.71+r)
    bend(top-r,-1.714)
    bend(0.144+r,-1.714)
    bend(0.144,-1.714+r)
    Paint.face(k,x,0.46,-0.002,0.058,0.085,M.iron+0x868475)
end

-- The loose ridge stands proud of the cloth. Its two sides taper back to the bale.
local function fold(k,x,y,dx,drop)
    k:tri(x-0.086,y,-0.01,x+dx,y-drop,-0.01,x,y-0.042,0.017,canvas)
    k:tri(x,y-0.042,0.017,x+dx,y-drop,-0.01,x+0.086,y,-0.01,0x42635f)
    k:tri(x-0.086,y,-0.01,x,y-0.042,0.017,x+0.086,y,-0.01,canvas)
end

-- The diagonal has sawn edges and butts against both uprights inside the straps.
local function brace(k,w,h)
    local x = w*0.31-0.15
    local lo,hi = 0.256,h+0.032
    for s=-1,1,2 do
        k:box(s*(x+0.05),0.144+h/2,0.02,0.1,h-0.08,0.06,pine)
    end
    local function edge(y,z,u,v)
        k:tri(-x,lo+y,z,x,hi+y,z,x,hi+u,v,pine)
        k:tri(-x,lo+y,z,x,hi+u,v,-x,lo+u,v,pine)
    end
    edge(-0.06,-0.01,-0.06,0.044)
    edge(-0.06,0.044,0.06,0.044)
    edge(0.06,0.044,0.06,-0.01)
end

local function pallet(k,w,seed)
    local wrapped = seed%3 == 1
    local h,r = 1.38+seed%4*0.13,wrapped and 0.132 or 0.018
    skid(k,w,seed)
    k:bevel(0,0.144+h/2,-0.86,w-0.032,h,1.7,wrapped and canvas or boards[seed%3+1],r,r,wrapped)
    for s=-1,1,2 do band(k,s*w*0.31,h,r) end
    if wrapped then
        fold(k,-w*0.24,h,0.17+seed%5*0.018,0.39+seed%4*0.061)
        fold(k,w*0.235,h-0.013,-0.141,0.29+seed%5*0.019)
        fold(k,-0.062,h-0.02,-0.118,0.24)
    else
        brace(k,w,h)
    end
    Paint.face(k,0.13,0.56,-0.006,0.33,0.216,0xcec6ae,-4)
    Paint.face(k,0.09,0.603,-0.002,0.16,0.046,0x895335,-4)
end

-- The loose hem starts on the lower front edge of the octagonal roll.
local function curtain(k,w,front,color,seed)
    local half = w/2-0.126
    local turn = 0.124/math.sqrt(2)
    local y,z = 2.316-turn,front-0.128+turn
    local x,low = (seed%5-2)*half*0.09,2.148+seed%3*0.009
    k:rod(-half,2.316,front-0.128,half,2.316,front-0.128,0.124,color,8)
    k:tri(-half,y,z,-half,2.184,z-0.021,x,low,z-0.008,color)
    k:tri(-half,y,z,x,low,z-0.008,half,y,z,color)
    k:tri(half,y,z,x,low,z-0.008,half,2.177,z-0.031,color)
end

-- Keep the same footprint and roof as the sealed container at distance.
function Loads.draw(k,color,seed)
    local side = math.abs(k.s) < 0.5
    local w,d,n = side and 6.1 or 2.46,side and 2.46 or 6.1,side and 3 or 1
    local front = d/2
    k:box(0,0.09,0,w,0.18,d,steel)
    k:box(0,2.52,0,w,0.16,d,color)
    k:box(0,1.31,-front+0.055,w-0.08,2.26,0.11,color)
    local ribs = math.floor((front-0.21)/0.375)
    for s=-1,1,2 do
        k:box(s*(w/2-0.073),1.31,-0.013,0.076,2.26,d-0.246,color)
        k:box(s*(w/2-0.063),1.31,front-0.068,0.126,2.26,0.136,steel)
        local wall = k:at(s*(w/2-0.035),0,0,s*90)
        for i=-ribs,ribs do
            local x = i*0.375
            vertical(wall,x-0.082,0,x-0.042,0.035,0.18,2.44,color)
            vertical(wall,x-0.042,0.035,x+0.042,0.035,0.18,2.44,color)
            vertical(wall,x+0.042,0.035,x+0.082,0,0.18,2.44,color)
        end
    end
    curtain(k,w,front,color-M.iron,seed)
    local pitch = (w-0.3)/n
    for i=1,n do
        pallet(k:at(pitch*(i-(n+1)/2),0.18,front-0.15),pitch-0.046,seed+i+(k.s < -0.5 and 1 or 0))
    end
end

-- On the shut boxes the handle turns on the existing inner locking rod.
function Loads.latch(k,stack,seed)
    if stack.x == -14 or seed%3 ~= 0 then return end
    local endwall = k:at(0,0,0,stack.x == 9 and -90 or 90)
    local s = seed%2 == 0 and 1 or -1
    local x = 0.52*s
    endwall:box(x,0.92,3.034,0.12,0.18,0.036,steel)
    endwall:rod(0.27*s,0.937,3.056,0.58*s,0.907,3.078,0.021,M.iron+0x99937e,7)
    endwall:rod(0.415*s,0.923,3.066,0.575*s,0.908,3.078,0.029,strap,6)
    endwall:tri(x-0.052,0.84,3.025,x,0.47-seed%5*0.046,3.025,x+0.024,0.84,3.025,M.iron+0xa25732)
    endwall:box(x,0.821,3.078,0.065,0.15,0.022,M.iron+0xc3813b)
end

return Loads
