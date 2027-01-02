local M = require("games.linden.scenery.materials")
local Profiles = require("games.linden.klint.homes.facade.profiles")
local Stoop = require("games.linden.klint.homes.stoop")
local Portal = {}
local iron,warm,enamel = M.iron+0x2f3536,0x01ffca83,M.lacquer+0x243238

local function facing(d) return d.z<0 and -1 or 1 end

-- The converted mills kept the riveted guards on their jambs. Carts polished a strip below the rivets.
local function guards(k,d,y,z,seed)
    local h = 0.27+seed%4*0.044
    for side=-1,1,2 do
        local x = d.x+side*(d.width/2+0.15)
        k:panel(x,y+h/2,z+0.006,0.266,h,seed%2==0 and iron or M.iron+0x685748)
        for i=-1,1,2 do k:panel(x+i*0.101,y+h-0.032,z+0.012,0.019,0.019,0x939184) end
        local v,r = y+0.15+(seed+side)%5*0.013,z+0.012
        k:tri(x-0.091,v,r,x+0.113,v+0.021,r,x-0.02,v+0.023,r,0x999484)
        k:tri(x-0.026,v-0.038,r,x+0.08,v-0.02,r,x+0.034,v-0.016,r,0x79786d)
    end
end

-- The left jamb holds a single switch or the intercom for the whole stair. Old fixing holes survive a replacement.
local function bell(k,b,d,x,y,z,trim)
    local seed = d.unit and d.unit.seed or b.seed
    local shared = d.style=="street"
    local w,h = shared and 0.18 or 0.078,shared and 0.32 or 0.137
    local brass = b.style=="luxury" or b.skin=="clapboard" and seed%3==0
    local metal = brass and M.lacquer+0xad8a50 or seed%2==0 and M.iron+0x777e79 or iron
    if b.style=="tenement" or b.skin=="trailer" or not brass and seed%4==0 then
        k:panel(x-0.018,y+0.009,z+0.005,w+0.044,h+0.065,trim-0x1d1b16)
        for side=-1,1,2 do k:panel(x-0.018,y+side*(h/2+0.019),z+0.01,0.013,0.012,iron) end
    end
    Profiles.bell(k,x,y,z,w,h,metal)
    if shared then
        for i=0,2 do
            k:panel(x,y+0.08+i*0.023,z+0.037,0.123,0.011,0x1b2020)
            for j=-1,1 do
                local worn = not brass and seed%9==i*3+j+1
                k:panel(x+j*0.043,y+0.014-i*0.046,z+0.037,0.031,0.027,worn and 0xe7ddbf or 0xb9b49f)
            end
        end
        k:panel(x,y-0.124,z+0.037,0.031,0.027,0xb9b49f)
    else
        k:panel(x,y,z+0.037,0.049,0.073,0x1b2020)
        k:panel(x,y-0.005,z+0.043,0.033,0.044,seed%3==1 and 0xc3ac78 or 0xe7ddbf)
    end
end

-- A small gabled roof shelters the door of a timber house.
local function gablet(k,x,y,z,out,w,color,roof)
    local face = out*z
    local front,half,low,high = face+out*1.02,w/2+0.5,y+2.5,y+2.98
    for s=-1,1,2 do
        local function slope(h,up)
            if (s>0)==(out>0)==up then
                k:tri(x,high+h,face,x,high+h,front,x+s*half,low+h,front,roof)
                k:tri(x,high+h,face,x+s*half,low+h,front,x+s*half,low+h,face,roof)
            else
                k:tri(x,high+h,face,x+s*half,low+h,front,x,high+h,front,roof)
                k:tri(x,high+h,face,x+s*half,low+h,face,x+s*half,low+h,front,roof)
            end
        end
        slope(0.06,true)
        slope(0,false)
    end
    k:tri(x-out*(half-0.1),low,front-out*0.05,x+out*(half-0.1),low,front-out*0.05,x,high,front-out*0.05,color)
end

-- Frame, canopy and lamp around a street door that people really use, on either side of the house.
function Portal.draw(k,b,d,z,color,roof)
    local y,w,out = b.heights[0],d.width,facing(d)
    for side=-1,1,2 do k:box(d.x+side*(w/2+0.15),y+1.16,out*(z+0.06),0.3,2.32,0.26,color) end
    k:box(d.x,y+2.3,out*(z+0.08),w+0.72,0.34,0.32,color)
    if roof then gablet(k,d.x,y,z,out,w,color,roof)
    else k:box(d.x,y+2.55,out*(z+0.52),w+1.1,0.11,1.16,iron) end
    k:box(d.x,y+2.46,out*(z+0.5),0.46,0.05,0.15,warm)
    if k.detail>0 then return end
    if out>0 then
        k:box(d.x+w/2+0.15,y+1.72,z+0.195,0.26,0.2,0.012,enamel)
        if not b.host then
            bell(k,b,d,d.x-w/2-0.15,y+1.27,z+0.19,color)
            if b.style=="loft" then guards(k,d,y+0.086,z+0.19,b.seed) end
        end
    end
    for side=-1,1,2 do k:box(d.x+side*(w/2+0.42),y+2.68,out*(z+0.3),0.03,0.4,0.03,iron,0,side*0.5) end
end

-- One flight of stone steps with cheeks and a handrail.
function Portal.steps(k,b)
    for _,f in ipairs(Stoop.flights(b)) do
        local stone,s = M.exterior(M.concrete)+0x8f887b,f.side
        for i=1,f.count do
            local h = f.high-(i-1)*f.rise
            k:box(f.x,h/2-0.02,s*(f.z+(i-0.5)*Stoop.tread),Stoop.width,h,Stoop.tread+0.01,stone)
        end
        for side=-1,1,2 do
            local x = f.x+side*(Stoop.width/2+0.1)
            k:box(x,f.high*0.5,s*(f.z+f.run*0.28),0.2,f.high+0.06,f.run*0.56,stone)
            k:box(x,f.high*0.25,s*(f.z+f.run*0.76),0.2,f.high*0.5+0.06,f.run*0.48,stone)
            k:tube(x,f.high+0.9,s*f.z,x,f.high*0.35+0.9,s*(f.z+f.run),0.022,0.022,5,iron)
            for _,t in ipairs({0.03,0.5,0.97}) do
                k:box(x,f.high*(1-t*0.65)/2+0.45,s*(f.z+t*f.run),0.03,f.high*(1-t*0.65)+0.9,0.03,iron)
            end
        end
    end
end

function Portal.lights(renderer,b,power)
    if power<=0 then return end
    for _,d in ipairs(b.plans[0].doors) do
        if d.street then
            local x,z = b:point(d.x,facing(d)*(b.d/2+0.8))
            renderer:light(x,b.y+b.heights[0]+2.4,z,4.6,0xffcf90,0.72*power)
        end
    end
end

return Portal
