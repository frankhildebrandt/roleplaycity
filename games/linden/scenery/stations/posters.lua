local B = require("games.linden.scenery.stations.brand")
local Paint = require("games.linden.scenery.traces.paint")
local Posters = {}

-- Each print is built from flat shapes on the outside of the workshop.
local function headland(k)
    k:tri(-1.95,-0.5,0.043, 0.79,-0.5,0.043, -0.957,0.174,0.043, B.deep)
    k:tri(-1.95,-0.5,0.043, -0.957,0.174,0.043, -1.95,0.308,0.043, B.deep)
    k:tri(-1.57,-0.38,0.051, -0.736,-0.38,0.051, -1.151,0.707,0.051, B.ice)
    k:tri(-0.818,-0.38,0.057, 0.12,-0.38,0.057, -0.35,0.431,0.057, B.teal)
    k:tri(-1.17,-0.38,0.062, -0.143,-0.38,0.062, -0.657,0.213,0.062, B.ink)
    for i = 1, 5 do
        local x = 0.298*i+0.125
        local h = 0.26+0.124*((i+1)%3)
        k:tri(x-0.218,-0.46,0.048, x+0.218,-0.46,0.048, x,h,0.048, B.ink)
    end
end

local function lighthouse(k)
    k:tri(-1.95,-0.516,0.038, 1.314,-0.516,0.038, -0.933,-0.013,0.038,B.ink)
    k:tri(-1.95,-0.516,0.038, -0.933,-0.013,0.038, -1.95,-0.174,0.038,B.ink)
    k:tri(-1.091,-0.104,0.042, -0.642,-0.104,0.042, -0.746,0.666,0.042,B.ice)
    k:tri(-1.091,-0.104,0.042, -0.746,0.666,0.042, -0.997,0.666,0.042,B.ice)
    Paint.face(k,-0.867,0.257,0.047,0.353,0.158,B.service)
    Paint.face(k,-0.867,0.612,0.047,0.419,0.125,B.ink)
    Paint.face(k,-0.867,0.754,0.049,0.226,0.151,B.warm)
    k:tri(-1.095,0.837,0.051, -0.643,0.837,0.051, -0.87,1.022,0.051,B.ink)
    k:tri(-0.726,0.765,0.056, 1.894,0.512,0.056, 1.894,0.947,0.056,B.ice)
end

local function rooftops(k)
    for i = 0, 7 do
        local x, top = i*0.484-1.696, 0.039+(i*3%5)*0.129
        local shade = i%2 == 0 and B.ink or B.deep
        Paint.face(k,x,top/2-0.209,0.051,0.474,top+0.52,shade)
        k:tri(x-0.243,top+0.041,0.052, x+0.243,top+0.041,0.052, x,top+0.308,0.052,shade)
        for j = -1, 1, 2 do Paint.face(k,x+j*0.097,top-0.092,0.057,0.087,0.148,B.warm) end
    end
end

local town = {draw = rooftops, sky = 0x367184, title = "Noch eine Runde?"}
local pass = {draw = headland, sky = 0x89bba8, title = "Kraft fürs Kap."}
local coast = {draw = lighthouse, sky = 0xe58953, title = "Leise an die See."}
local campaign = {
    fjord_nordwall = town, fjord_westbogen = town, fjord_suedhafen = coast,
    fjord_kamm = pass, fjord_forst = pass, fjord_silbersee = coast, fjord_oststrand = coast,
}

function Posters.draw(frame, site)
    local ad = campaign[site.id]
    for _, s in ipairs({-1, 1}) do
        local k = frame:at(17.4,1.87,s*6.205,s == 1 and 0 or 180)
        k:box(0,0,0, 4.12,2.794,0.038,B.ink)
        Paint.face(k,0,0.323,0.022,3.911,1.859,ad.sky)
        k:tube(0.633,0.429,0.023, 0.633,0.429,0.031, 0.463,0.463,24,0xffd371)
        ad.draw(k)
        Paint.face(k,0,-0.512,0.068,3.912,0.178,B.teal)
        Paint.face(k,0,-0.582,0.072,3.912,0.059,B.glow)
        B.mark(k,-1.558,-0.946,0.041,0.386)
    end
end

function Posters.label(sign, site)
    for s = -1, 1, 2 do
        local degrees = s == 1 and 0 or 180
        sign(campaign[site.id].title, 17.4+0.327*s, 0.917, s*6.258, 0.346, degrees, B.ice)
        sign(site.name, 17.4, 3.931, s*6.251, 0.367, degrees, B.ice)
    end
end

return Posters
