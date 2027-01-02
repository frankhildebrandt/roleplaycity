local M = require("games.linden.scenery.materials")
local Hall = require("games.linden.klint.community.hall")
local Fittings = require("games.linden.klint.community.church_fittings")
local oak,brass,linen = M.planks+0x663827,0xc59c52,0xf5ebd7
local Church = {skin=M.exterior(M.brick)+0x854639,trim=oak,floor=M.planks+0xb98d64}
local Order = require("games.linden.klint.civic.order")
local Weather = require("games.linden.klint.civic.weather")
local brick,lime = M.exterior(M.brick)+0x854639,M.exterior(M.concrete)+0xcfc4ae
local soot,salt,pane = M.exterior(M.concrete)+0x665e52,M.exterior(M.brick)+0xb39a88,M.glass+0x2c3a52
local ruby = M.wear+0x802936

local function cross(k,y,z,h,paint)
    k:box(0,y,z,h*0.095,h,0.13,paint)
    k:box(0,y+h*0.19,z,h*0.59,h*0.094,0.14,paint)
end

function Church.fit(b)
    Hall.front(b,"St. Ansgar")
    b:box(0,0.013,-10.71,2.54,0.026,20.8,ruby)
    for s=-1,1,2 do
        b:box(s*1.14,0.029,-10.71,0.052,0.011,20.8,brass)
        for i=1,7 do Hall.pew(b,s*5.05,-6.7-i*1.65,6.7,ruby) end
        b:box(s*3.25,3.55,-24.68,1.12,5.35,0.15,ruby)
        b:box(s*3.25,1.02,-24.58,1.14,0.095,0.095,brass)
        b:prop("krankenhaus_gruenpflanze",s*4.62,-23.9)
    end
    Fittings.wainscot(b)
    b:solid(0,0.52,-21.75,3.5,1.04,1.38)
    b:solid(-4.84,0.57,-20.56,0.82,1.14,0.7)
    b:solid(9.3,0.57,-5.72,2,1.14,0.36)
    b:solid(-9.3,0.5,-5.9,1.4,1,0.5)
    for s=-1,1,2 do
        b:prop("blumenvase",s*0.72,-21.9,0,1.026)
        b:prop("tulpen",s*0.72,-21.9,s*40,1.11)
    end
    for i,number in ipairs({"214","87","330","12"}) do b:sign(number,6.9,3.34-i*0.27,-24.79,0.2,0,0xf5ebd7,true) end
    b:solid(4.87,0.5,-20.56,1.36,1,1.36)
    b:light(0,3.41,-22.63,6,0xffce88,1.28)
end

local function glass(k,x,z)
    local colors = {0x3e6089dd,0x3edf922f,0x3eb73846,0x3e3da99d}
    for i=-2,2 do
        local u = x+i*0.58
        if k.detail>1 then k:box(u,3.72,z,0.53,5.57,0.052,colors[(i+2)%4+1])
        else
            k:box(u,3.67,z,0.055,5.8,0.12,oak)
            for j=0,5 do
                local y = 1.37+j*0.94
                k:box(u,y,z,0.53,0.87,0.052,colors[(i+j*3)%4+1])
                k:box(u,y+0.45,z,0.6,0.055,0.11,oak)
            end
        end
    end
end

-- A stepped buttress. Its sloped offsets shed the rain, which stains the stone below them.
local function buttress(k,x)
    k:box(x,3.1,0.33,0.72,6.2,0.5,lime)
    k:box(x,6.4,0.26,0.56,0.5,0.36,lime)
    k:tri(x-0.36,6.2,0.58,x+0.36,6.2,0.58,x+0.28,6.45,0.44,lime)
    k:tri(x-0.36,6.2,0.58,x+0.28,6.45,0.44,x-0.28,6.45,0.44,lime)
    k:tri(x-0.28,6.65,0.44,x+0.28,6.65,0.44,x,7.1,0.17,lime)
    k:box(x,4.44,0.62,0.15,3.31,0.09,0x01ffc978)
    if k.detail<2 then Weather.wash(k,x,6.18,0.586,0.6,1.1+x%0.7,soot,lime) end
end

-- What the street shows of the church from every distance: a gabled portal, lancets and limestone buttresses.
function Church.relief(k)
    cross(k,5.05,0.4,2.7,brass)
    Order.rake(k,-3.05,5.95,0,7.5,0.12,0.62,0.34,lime)
    Order.rake(k,0,7.5,3.05,5.95,0.12,0.62,0.34,lime)
    for s=-1,1,2 do
        glass(k,s*4.4,0.086)
        Order.rake(k,s*4.4-1.75,6.75,s*4.4,7.45,0.12,0.5,0.24,lime)
        Order.rake(k,s*4.4,7.45,s*4.4+1.75,6.75,0.12,0.5,0.24,lime)
        for _,x in ipairs({6.62,9.15,11.5}) do buttress(k,s*x) end
        for _,x in ipairs({7.9,10.35}) do
            Hall.blind(k,s*x,1.35,4.9,0.17,0.72,1.35,lime,true)
            Hall.blind(k,s*x,1.55,4.9,0.19,0.5,0.98,pane,true)
            if k.detail<2 then
                k:box(s*x,3.4,0.2,0.07,3.9,0.08,oak)
                for i=0,2 do k:box(s*x,2.3+i*1.15,0.2,1,0.06,0.08,oak) end
                Weather.runs(k,s*x,1.34,0.168,1.5,3,0.6,math.floor(x*3)+s,salt,brick)
            end
        end
    end
    Hall.courses(k,12,0.32,0.32,1,0.64,lime)
    Hall.courses(k,12,6.95,6.95,1,0.22,lime)
end

function Church.draw(k,b)
    Church.relief(k)
    Hall.drawPews(k,b)
    Fittings.niche(k)
    Fittings.altar(k:at(0,0,-21.75))
    Fittings.ambo(k:at(-4.84,0,-20.56))
    k:box(6.9,2.68,-24.84,0.74,1.3,0.06,oak)
    if k.detail==0 then
        Fittings.organ(k:at(0,0,-0.15,180))
        Fittings.stations(k)
        Fittings.hymnals(k:at(9.3,0,-5.72,180))
        Fittings.leftBooks(k)
        Fittings.votives(k:at(-9.3,0,-5.9,180))
    end
    cross(k,4.19,-24.58,4.68,oak)
    for s=-1,1,2 do
        for i=0,3 do
            local z = -6.8-i*5.2
            k:rod(s*11.74,3.94,z,s*8,6.94,z,0.24,oak,4)
            k:box(s*6,7.03,z,12,0.33,0.36,oak)
        end
        for i=-1,1 do
            local x = s*(1.17+i*0.2)
            k:post(x,1.058,-21.92,0.061,0.37,linen)
            k:oval(x,1.48,-21.92,0.022,0.055,0.022,8,0x01ffcb61)
        end
    end
    for _,z in ipairs({-8,-14,-20}) do Hall.pendant(k,0,z,4.53,1.27) end
    k:post(4.87,0,-20.56,0.54,0.76,0xb5a891,0.23)
    k:post(4.87,0.75,-20.56,0.27,0.31,0xddd2bb,0.68,12)
    k:post(4.87,1.06,-20.56,0.55,0.018,0x87a9b5,nil,12)
end

return Church
