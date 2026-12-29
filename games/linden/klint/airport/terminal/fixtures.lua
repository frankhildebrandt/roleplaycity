local M = require("games.linden.scenery.materials")
local Paint = require("games.linden.scenery.traces.paint")
local F = {}
local iron, aluminum, vinyl = M.iron+0x353838, 0x929896, 0x394946
local navy,amber,white = 0x122933,0xd3983d,0x01fff0c9

local function chairs(k,n,upholstered)
    if k.detail > 1 then return end
    k:box(0,0.32,0,n*0.79,0.11,0.17,iron)
    for s = -1,1,2 do
        local x = (n-1)*s*0.32
        k:box(x,0.2,0,0.088,0.4,0.11,aluminum)
        k:box(x,0.06,0,0.12,0.075,0.61,aluminum)
    end
    for i = 1,n do
        local x = (i-(n+1)/2)*0.79
        if not upholstered then
            k:box(x,0.444,0,0.703,0.129,0.64,vinyl)
            k:box(x,0.732,0.29,0.703,0.51,0.14,vinyl)
        end
        if k.detail == 0 then
            k:box(x-0.381,0.595,0,0.047,0.24,0.1,aluminum)
            k:box(x-0.381,0.741,0,0.068,0.063,0.53,iron)
            k:box(x,0.69,0.371,0.582,0.04,0.051,aluminum)
        end
    end
end

-- The terminal collects every cushion for instancing. The central bus station draws its own.
function F.seats(site,x,z,dir,count)
    local pads = site.pads
    site.part(chairs,x,z,dir,count,pads~=nil)
    local yaw = math.rad(dir)
    local c,s = math.cos(yaw),math.sin(yaw)
    local w = count*0.79
    site.solid(x,z,math.abs(c)>0.5 and w or 0.73,math.abs(c)>0.5 and 0.73 or w,1)
    for i = 1,count do
        local u = (i-(count+1)/2)*0.79
        site.seat(x+c*u,z-s*u,dir)
        if pads then pads[#pads+1]={x=x+c*u,z=z-s*u,yaw=dir} end
    end
end

local function placard(k,w,y,support)
    if k.detail > 1 then return end
    k:bevel(0,y,0,w,0.87,0.17,iron,0.037,0.031)
    k:box(0,y,0.084,w-0.058,0.799,0.022,navy)
    k:box(0,y-0.344,0.095,w-0.071,0.046,0.012,amber)
    for s = -1,1,2 do
        local x = s*w*0.42
        k:rod(x,y+0.415,0,x,support,0,0.021,iron,8)
        if k.detail == 0 then
            k:post(x,y+0.43,0,0.046,0.091,aluminum)
            k:post(x,y+0.517,0,0.034,0.043,iron)
            k:box(x,support-0.057,0,0.172,0.049,0.135,iron)
            for t = -1,1,2 do
                Paint.face(k,s*(w/2-0.069),y+t*0.29,0.098,0.024,0.024,aluminum,45)
            end
        end
    end
    if k.detail == 0 then
        k:box(0,y+0.38,0.096,w-0.094,0.018,0.023,aluminum)
        k:box(0,y-0.402,0.065,w-0.089,0.024,0.053,0x0f1d23)
    end
end

function F.sign(site,text,x,y,z,dir,w,support)
    site.part(placard,x,z,dir,w,y,support or 6.3)
    site.sign(text,x+math.sin(math.rad(dir))*0.107,y,z+math.cos(math.rad(dir))*0.107,dir,
        math.min(0.52,1.42*(w-0.34)/#text))
end

local function lamp(k)
    if k.detail >= 2 then return end
    k:bevel(0,5.77,0,3.8,0.17,0.67,iron,0.027)
    for s = -1,1,2 do
        k:box(s*1.63,6.02,0,0.055,0.54,0.055,aluminum)
        k:box(0,5.66,0.145*s,3.57,0.061,0.168,white)
    end
end

function F.lamp(site,x,z)
    site.part(lamp,x,z,0)
    site.light(x,5.48,z,10.6,0xffedce,1.76)
end

local function desk(k,w)
    if k.detail > 1 then return end
    k:box(0,0.5,0,w-0.17,0.94,1.09,M.planks+0x654738)
    k:bevel(0,1.02,0,w,0.13,1.24,0x998874,0.022)
    k:box(0,0.14,0,w-0.13,0.22,1.11,iron)
    k:box(-0.49,1.15,0,0.46,0.15,0.38,iron)
    k:bevel(-0.49,1.424,0,0.62,0.46,0.52,0xa69b85,0.028)
    if k.detail > 0 then return end
    Paint.face(k:at(-0.49,1.43,-0.27,180),0,0,0,0.53,0.36,0x152624)
    for i = 1,4 do Paint.face(k,-0.49,1.3+i*0.046,0.27,0.34,0.022,iron) end
    k:box(-0.49,1.12,-0.45,0.56,0.063,0.21,0xc0b89f)
    k:box(0.6,1.115,0,0.33,0.06,0.41,0xe3dbc9,16)
    k:box(0.54,1.157,0,0.019,0.022,0.23,navy,8)
    k:box(1.13,1.15,-0.22,0.26,0.13,0.23,iron)
    k:box(1.13,1.25,-0.22,0.34,0.072,0.1,0x242727)
end

function F.desk(site,x,z,w)
    site.part(desk,x,z,0,w)
    site.solid(x,z,w,1.24,1.1)
    F.seats(site,x,z-1.42,180,1)
end

return F
