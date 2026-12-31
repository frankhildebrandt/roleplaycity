local Paint = require("games.linden.scenery.traces.paint")
local Coffee = require("games.linden.scenery.traces.models.coffee")
local Garage = require("games.linden.scenery.traces.models.garage")
local Tools = require("games.linden.scenery.traces.models.tools")
local Wear = require("games.linden.klint.arcade.wear")
local zinc, charcoal = 0x7f827d,0x2d3031
local covers = {0x746e54,0x754136,0x545e5d,0xab8b59,0x274448}
local counter = {
    news = {Coffee.zeitung,Coffee.lesebrille},
    tires = {Garage.altreifen,Garage.oelkanister},
    keys = {Tools.schraubendreher,Tools.schraubenschale},
    deli = {Coffee.butterbrot,Coffee.pappbecher},
    radio = {Garage.batterie,Garage.kabeltrommel},
    coffee = {Coffee.thermoskanne,Coffee.milchkanne},
    tools = {Tools.werkzeugkasten,Tools.hammer},
    watches = {Coffee.lesebrille,Tools.schraubenschale},
}

local function display(k,b,color)
    if b.trade == "news" then
        k:box(0,0.18,0,0.36,0.36,0.12,color)
        Paint.face(k,0,0.27,0.067,0.29,0.066,b.ink)
        Paint.face(k,0,0.12,0.067,0.17,0.12,charcoal)
    elseif b.trade == "tires" then
        k:rod(0,0.24,-0.14,0,0.24,0.12,0.24,charcoal,10)
        k:rod(0,0.24,0.12,0,0.24,0.135,0.14,zinc,10)
        k:rod(0,0.24,0.135,0,0.24,0.148,0.072,charcoal,8)
    elseif b.trade == "radio" then
        k:box(0,0.17,0,0.44,0.34,0.24,charcoal)
        k:rod(-0.088,0.162,0.11,-0.088,0.162,0.136,0.105,zinc,8)
        Paint.face(k,0.131,0.26,0.13,0.13,0.044,b.ink)
    elseif b.trade == "keys" or b.trade == "tools" then
        k:box(0,0.23,0,0.061,0.36,0.07,b.trade=="keys" and 0xc3aa6f or color)
        k:loop(0,0.37,0,0.076,0.076,0.032,zinc,true)
        k:box(0.056,0.08,0,0.11,0.047,0.065,zinc)
    elseif b.trade == "watches" then
        k:box(0,0.23,0,0.14,0.42,0.08,color)
        k:rod(0,0.23,0,0,0.23,0.068,0.129,b.ink,10)
        k:rod(0,0.23,0.068,0,0.23,0.074,0.096,charcoal,10)
    else
        local height = b.trade == "coffee" and 0.29 or 0.36
        k:post(0,0,0,0.102,height,color,nil,7)
        k:post(0,height,0,0.11,0.043,zinc,nil,7)
        Paint.face(k,0,height*0.54,0.11,0.13,0.083,b.ink)
    end
end

return function(k,b)
    local z = b.face
    k:box(0,0.57,0.46-z,b.w-0.51,0.99,0.51,charcoal)
    for row = 1,3 do
        local y = 0.51+row*0.55
        k:box(0,y,0.45-z,b.w-0.37,0.067,0.49,zinc)
        local count = math.floor(b.w/0.61)
        for i = 1,count do
            local color = covers[(i+2*row)%#covers+1]
            local x = (i-(count+1)/2)*0.54
            if k.detail == 0 then
                display(k:at(x,y+0.034,0.48-z),b,color)
            else
                k:box(x,y+0.22,0.48-z,0.4,0.38,0.22,color)
            end
        end
    end
    k:box(b.w/2-1.32,1.28,z-0.23,0.52,0.26,0.39,charcoal)
    k:box(b.w/2-1.32,1.46,z-0.23,0.31,0.114,0.18,zinc)
    if k.detail > 0 then return end
    local top = 1.15
    local rack = k:at(-b.w*0.23,top,z-0.56,13)
    rack:box(0,0.51,-0.21,1.69,1.02,0.054,charcoal)
    for row = 0,1 do
        local y = row*0.55
        rack:box(0,y+0.019,0,1.69,0.038,0.43,zinc)
        for i = -1,1 do display(rack:at(i*0.54,y+0.038,0),b,covers[i+2*row+2]) end
    end
    local items = counter[b.trade]
    local left = k:at(-0.24,top,z-0.31,-7)
    local right = k:at(0.57,top,z-0.32,16)
    items[1](left)
    items[2](right)
    Coffee.kassenbon(k:at(0.96,top,z-0.01,23))
    Wear[b.trade](k:at(0,top,z),left,right)
end
