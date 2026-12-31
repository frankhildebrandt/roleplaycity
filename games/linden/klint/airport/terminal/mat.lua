local M = require("games.linden.scenery.materials")
local Paint = require("games.linden.scenery.traces.paint")
local iron, rubber, rib = M.iron+0x303c40, 0x283335, 0x445151
local floor, base, crest = 0.026, 0.035, 0.038

-- A mitred steel lip rises from the hall floor to the granulated rubber.
local function rim(k,w,d)
    local x,z = w/2,d/2
    for i=0,3 do
        local side = k:at(0,0,0,i*90)
        local a,b,c = x-0.045,x-0.065,z-0.065
        side:tri(-a,floor,z, a,floor,z, b,base,c, iron)
        side:tri(-a,floor,z, b,base,c, -b,base,c, iron)
        side:tri(a,floor,z, x,floor,z-0.045, b,base,c, iron)
        x,z = z,x
    end
end

-- Both flanks of the 3 mm rib taper down to the mat where shoes have worn it away.
local function ridge(k,a,b,z)
    local l,r = a+0.028,b-0.028
    local u,v = z-0.0105,z+0.0105
    k:tri(a,base,u, a,base,v, l,crest,z, rib)
    k:tri(a,base,u, l,crest,z, r,crest,z, rib)
    k:tri(a,base,u, r,crest,z, b,base,u, rib)
    k:tri(l,crest,z, a,base,v, b,base,v, rib)
    k:tri(l,crest,z, b,base,v, r,crest,z, rib)
    k:tri(r,crest,z, b,base,v, b,base,u, rib)
end

-- Alternate footfalls through the doors. At counters, wear stays below the serving slot.
local function tread(z,d,drift)
    if not drift then return 0,0.37-1.7*(z-d*0.2)^2 end
    local step = math.sin(math.pi*(z+d/2)/0.61)
    return z*drift+0.13*step,0.31*math.abs(step)
end

return function(k,w,d,drift,outside)
    if k.detail>1 then return end
    if k.detail==1 then
        Paint.sheet(k,0,0.032,0,w,d,iron)
        Paint.sheet(k,0,base,0,w-0.13,d-0.13,rubber)
        for i=-9,9 do Paint.sheet(k,0,crest,i*d/21,w-0.2,0.021,rib) end
        return
    end
    rim(k,w,d)
    Paint.sheet(k,0,base,0,w-0.13,d-0.13,M.asphalt+rubber)
    if outside then
        local z = outside*(d/2-0.23)
        Paint.spot(k,z*drift,0.0365,z,0.47,0.14,0x1c292a,{1,0.73,1.1,0.78,1,0.61,1,0.94})
    end
    local edge = w/2-0.1
    for i=-9,9 do
        local z = i*d/21
        local x,r = tread(z,d,drift)
        if r<0.18 then
            ridge(k,-edge,edge,z)
        else
            ridge(k,-edge,x-r,z)
            ridge(k,x+r,edge,z)
        end
    end
end
