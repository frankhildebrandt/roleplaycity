local M = require("games.linden.scenery.materials")
local Stoop = require("games.linden.klint.homes.stoop")
local Portal = {}
local iron,warm,enamel = M.iron+0x2f3536,0x01ffca83,M.lacquer+0x243238

local function facing(d) return d.z<0 and -1 or 1 end

-- Frame, canopy and lamp around a street door that people really use, on either side of the house.
function Portal.draw(k,b,d,z,color)
    local y,w,out = b.heights[0],d.width,facing(d)
    for side=-1,1,2 do k:box(d.x+side*(w/2+0.15),y+1.16,out*(z+0.06),0.3,2.32,0.26,color) end
    k:box(d.x,y+2.3,out*(z+0.08),w+0.72,0.34,0.32,color)
    k:box(d.x,y+2.55,out*(z+0.52),w+1.1,0.11,1.16,iron)
    if k.detail>0 then return end
    if out>0 then k:box(d.x+w/2+0.15,y+1.72,z+0.195,0.26,0.2,0.012,enamel) end
    k:box(d.x,y+2.46,out*(z+0.5),0.46,0.05,0.15,warm)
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
