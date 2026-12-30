local C = require("games.linden.scenery.traces.palette")
local Paint = require("games.linden.scenery.traces.paint")
local Coffee = require("games.linden.scenery.traces.models.coffee")
local Lost = require("games.linden.scenery.traces.models.lost")
local Props = require("games.linden.scenery.corners.props")
local Diner = {}
local cherry, chrome, tiles = 0xb93c36, 0xbfc6bf, 0x2b4142
local booths = {-6.34,-3.06,3.06,6.34}
local seats = {-4.3,-2.58,-0.86,0.86,2.58,4.3}

function Diner.build(site)
    for _, x in ipairs(booths) do
        site:box(x,0.39,2.86, 0.83,0.78,1.44)
        for side = -1, 1, 2 do
            site:box(x+side*0.979,0.51,2.86, 0.73,1.02,1.52)
            site:seat(x+side*0.93,2.86,side*90)
        end
        site:light(x,2.41,2.86, 4.5,0xffbf79,0.83)
    end
    for _, x in ipairs(seats) do
        site:seat(x,-0.92,0)
        site:box(x,0.247,-0.92, 0.56,0.494,0.56)
    end
    site:box(0,0.51,-2.23, 10.77,1.02,0.86,0x277875,1)
    site:box(0,0.49,-4.47, 14.7,0.98,0.71,chrome,1)
    site:box(-6.52,1.17,-4.1, 1.54,2.34,0.84,cherry,1)
    site:label("Strammer Max",0,2.27,-4.683, 0.28,C.cream)
    site:label("mit Kaffee     6,50",0,1.84,-4.683, 0.18,C.yellow)
    site:light(0,2.82,-2.28, 8.3,0xffd690,1.34)
end

local function booth(k, i)
    k:post(0,0,0, 0.081,0.78,chrome)
    k:box(0,0.75,0, 0.83,0.08,1.44,C.cream)
    for side = -1, 1, 2 do
        k:box(side*0.973,0.298,0,0.634,0.181,1.467,0x842f2c)
        k:bevel(side*0.919,0.441,0,0.615,0.125,1.493,cherry,0.039,0.032)
        k:bevel(side*1.244,0.632,0,0.176,0.832,1.5,cherry,0.042)
        k:bevel(side*1.244,1.064,0,0.19,0.065,1.51,C.cream,0.024)
        k:box(side*1.024,0.105,0, 0.58,0.21,1.35,tiles)
    end
    k:post(0,2.57,0, 0.02,0.81,C.coal)
    k:post(0,2.49,0, 0.29,0.262,cherry,0.081,9)
    k:post(0,2.457,0, 0.25,0.04,0x18ffe7b0)
    if k.detail > 0 then return end
    Props.cup(k,0.2,0.79,0.24,C.cream)
    if i == 1 then Coffee.zeitung(k:at(-0.1,0.79,-0.19,-34)) end
    if i == 2 then Coffee.butterbrot(k:at(-0.13,0.79,0.05,90)) end
    if i == 3 then Coffee.kassenbon(k:at(0.06,0.79,-0.16,18)) end
    if i == 4 then Coffee.skatblatt(k:at(0,0.79,0)) end
    for s = -1, 1, 2 do
        k:post(s*0.089,0.79,0.573, 0.062,0.182,s == 1 and C.red or C.ochre,0.047)
        k:post(s*0.089,0.972,0.573, 0.041,0.061,C.cream,0.009)
    end
end

-- A painted road at sunset runs the full length of the end booths.
local function mural(k)
    k:box(0,1.91,0, 7.83,1.66,0.071,chrome)
    Paint.face(k,0,1.91,0.039, 7.68,1.52,C.navy)
    k:rod(0.9,1.98,0.041, 0.9,1.98,0.06, 0.518,C.yellow,14)
    for i = 0, 2 do Paint.face(k,0.9,1.89-i*0.095,0.063, 1.15,0.034,C.navy) end
    for s = -1, 1, 2 do
        local x = 3.84*s
        k:tri(x,1.7-s*0.54,0.068, x,1.7+s*0.54,0.068, -x*0.27,1.6,0.068,C.teal)
        for i = 0, 3 do
            local h = 0.25+i*0.19
            Paint.face(k,(1.41+i*0.598)*s,1.77,0.074, 0.052,h,C.coal)
            Paint.face(k,(1.41+i*0.598)*s,1.77+h/2,0.075, 0.26,0.053,C.cream)
        end
    end
    Paint.face(k,0,1.39,0.083, 7.68,0.473,tiles)
    k:tri(-2.51,1.157,0.087, 1.32,1.157,0.087, 0.9,1.72,0.087,C.cream)
    k:tri(-2.19,1.157,0.092, 1.19,1.157,0.092, 0.9,1.72,0.092,C.iron)
    k:tri(-0.74,1.157,0.096, -0.55,1.157,0.096, 0.81,1.68,0.096,C.yellow)
end

function Diner.draw(k)
    for i, x in ipairs(booths) do booth(k:at(x,0,2.86),i) end
    for _, x in ipairs(seats) do
        k:post(x,0,-0.92, 0.22,0.089,C.iron,0.124)
        k:post(x,0.08,-0.92, 0.061,0.322,chrome)
        k:post(x,0.388,-0.92,0.195,0.029,chrome,0.252,10)
        k:post(x,0.417,-0.92,0.252,0.064,cherry,0.261,10)
        k:post(x,0.481,-0.92,0.261,0.025,cherry,0.232,10)
    end
    k:box(0,1.04,-2.23, 10.98,0.102,1.03,C.cream)
    k:box(0,0.802,-1.771, 10.79,0.153,0.063,chrome)
    k:box(0,2.03,-4.76, 4.59,0.877,0.103,tiles)
    k:box(0,3.259,0, 17.34,0.059,9.76,0xeee2be)
    k:box(0,3.192,-2.18, 8.49,0.076,0.118,0x18ffefc1)
    for s = -1, 1, 2 do
        mural(k:at(8.63*s,0,0,-90*s))
        k:box(8.586*s,0.827,0, 0.118,0.128,9.72,cherry)
        k:box(8.586*s,0.725,0, 0.118,0.076,9.72,C.cream)
    end
    k:box(-6.51,1.33,-3.671, 1.32,1.78,0.046,0x366666)
    if k.detail > 0 then return end
    for i = -10, 10 do
        for j = -5, 5 do
            if (i+j)%2 == 0 then Paint.sheet(k,i*0.816,0.043,j*0.844, 0.812,0.84,tiles) end
        end
    end
    for _, x in ipairs({-3.49,1.64,4.76}) do
        Props.cup(k,x,1.091,-2.03,C.cream)
        Coffee.zuckerbrief(k:at(x-0.18,1.092,-2.08,24))
    end
    k:box(-3.94,1.41,-4.37, 1.69,0.852,0.583,C.iron)
    k:box(-3.94,1.39,-4.037, 1.55,0.448,0.155,C.coal)
    k:box(-3.94,1.128,-3.93, 1.61,0.045,0.36,chrome)
    Lost.pausenradio(k:at(-1.88,0.98,-4.27,12))
    k:box(-4.83,1.25,-2.33, 0.637,0.317,0.48,tiles)
    k:box(-4.83,1.422,-2.33, 0.604,0.052,0.46,chrome)
    k:box(-4.83,1.56,-2.196, 0.604,0.231,0.165,tiles)
    Paint.face(k,-4.83,1.56,-2.107, 0.51,0.146,0x1870c792)
    for i = 0, 2 do
        k:box(-4.4+i*0.469,1.548,-3.93, 0.158,0.146,0.09,chrome)
        Coffee.milchkanne(k:at(-4.4+i*0.469,1.15,-3.901))
        k:box(4.44,1.32+i*0.456,-4.56, 3.25,0.056,0.41,C.wood)
        for j = 0, 4 do k:post(3.13+j*0.6,1.348+0.456*i,-4.45, 0.11,0.29,(i+j)%2 == 0 and C.teal or cherry) end
    end
end

return Diner
