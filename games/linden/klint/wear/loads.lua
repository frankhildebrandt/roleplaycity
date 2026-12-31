local M = require("games.linden.scenery.materials")
local Paint = require("games.linden.scenery.traces.paint")
local Loads = {}
local steel, strap = M.iron+0x373c39, M.iron+0x414844
local pine, canvas = M.planks+0xb18a57, M.wear+0x345754
local boards = M.palette(M.planks,{0x8c633e,0x966d45,0xa37e51})

-- A curtain can open towards the crane or the central aisle, never into another box.
function Loads.opening(stack)
    if stack.count ~= 1 then return end
    if stack.x == 0 and math.abs(stack.z) == 12 then return stack.z > 0 and 180 or 0 end
    if stack.x == -6 and stack.z > 0 then return 90 end
    if stack.x == 9 and stack.z < 0 then return -90 end
end

-- The skids sit on the deck. A pair of fork scrapes on the apron lines up with their pockets.
local function pallet(k,w,seed)
    local wrapped = seed%3 == 1
    local h = 1.38+seed%4*0.13
    k:box(0,0.072,-0.86,w,0.144,1.72,M.planks+0x684d34)
    k:box(0,0.144+h/2,-0.86,w-0.032,h,1.7,wrapped and canvas or boards[seed%3+1])
    for s=-1,1,2 do
        local x = s*w*0.31
        Paint.face(k,s*0.41,0.068,0.005,0.27,0.097,0x281f18)
        Paint.face(k,x,0.144+h/2,-0.005,0.062,h,strap)
        Paint.sheet(k,x,0.149+h,-0.86,0.062,1.7,strap)
        if not wrapped then
            k:box(s*(w/2-0.084),0.144+h/2,0.024,0.105,h-0.012,0.068,pine)
        end
        Paint.sheet(k,s*0.41,-0.146,0.74,0.081,1.06+seed%3*0.12,M.concrete+0x918679,s*2)
    end
    if wrapped then
        k:tri(-w*0.27,h+0.144,-0.01,-0.27,h-0.52,0.036,0.29,h+0.144,-0.01,M.wear+0x416461)
    else
        local angle = math.atan2(h-0.14,w-0.31)
        Paint.face(k,0,0.144+h/2,0.004,(w-0.31)/math.cos(angle),0.098,pine,math.deg(angle))
    end
    Paint.face(k,0.13,0.61,0.011,0.33,0.216,0xcec6ae,-4)
    Paint.face(k,0.09,0.653,0.016,0.16,0.046,0x895335,-4)
end

-- Keep the same footprint and roof as the sealed container at distance.
function Loads.draw(k,color,seed)
    local side = math.abs(k.s) < 0.5
    local w,d,n = side and 6.1 or 2.46,side and 2.46 or 6.1,side and 3 or 1
    local front = d/2
    k:box(0,0.09,0,w,0.18,d,steel)
    k:box(0,2.52,0,w,0.16,d,color)
    k:box(0,1.31,-front+0.055,w-0.08,2.26,0.11,color)
    local ribs = math.floor((front-0.18)/0.275)
    for s=-1,1,2 do
        k:box(s*(w/2-0.058),1.31,-0.013,0.106,2.26,d-0.246,color)
        k:box(s*(w/2-0.063),1.31,front-0.068,0.126,2.26,0.136,steel)
        local wall = k:at(s*(w/2-0.005),0,0,s*90)
        for i=-ribs,ribs do
            Paint.face(wall,i*0.275,1.31,0.005,0.07,2.19,color+0x0d0d0d)
        end
    end
    k:rod(0.126-w/2,2.316,front-0.128,w/2-0.126,2.316,front-0.128,0.124,color,8)
    local pitch = (w-0.3)/n
    for i=1,n do
        pallet(k:at(pitch*(i-(n+1)/2),0.18,front-0.15),pitch-0.046,seed+i)
    end
end

-- On the shut boxes the handle turns on the existing inner locking rod.
function Loads.latch(k,stack,seed)
    if stack.x == -14 or seed%3 ~= 0 then return end
    local endwall = k:at(0,0,0,stack.x == 9 and -90 or 90)
    local s = seed%2 == 0 and 1 or -1
    local x = 0.52*s
    endwall:box(x,0.92,3.034,0.12,0.18,0.036,steel)
    endwall:box(0.407*s,0.92,3.065,0.34,0.056,0.039,M.iron+0x99937e)
    endwall:tri(x-0.052,0.84,3.025,x,0.47-seed%5*0.046,3.025,x+0.024,0.84,3.025,M.iron+0xa25732)
    endwall:box(x,0.821,3.078,0.065,0.15,0.022,0xc3813b)
end

return Loads
