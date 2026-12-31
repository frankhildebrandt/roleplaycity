local C = require("games.linden.scenery.traces.palette")
local Paint = require("games.linden.scenery.traces.paint")
local Balcony = require("games.linden.scenery.traces.models.balcony")
local Cargo = require("games.linden.scenery.traces.models.cargo")
local Coffee = require("games.linden.scenery.traces.models.coffee")
local Fishery = require("games.linden.scenery.traces.models.fishery")
local Garage = require("games.linden.scenery.traces.models.garage")
local Garden = require("games.linden.scenery.traces.models.gardening")
local Live = require("games.linden.scenery.traces.models.live")
local Lost = require("games.linden.scenery.traces.models.lost")
local Tools = require("games.linden.scenery.traces.models.tools")
local Yard = require("games.linden.scenery.traces.models.yard")
local incline = require("games.linden.klint.furniture.incline")

local function luggage(k,item)
    local carpet = item.seed%2==0 and 0x632730 or 0x254942
    k:bevel(0,0.187,0,1.26,0.1,0.68,carpet,0.025)
    k:box(0,0.16,0,1.27,0.025,0.69,C.ochre)
    for s=-1,1,2 do
        for t=-1,1,2 do
            k:rod(s*0.44,0.074,t*0.23,s*0.52,0.074,t*0.23,0.08,C.coal,7)
        end
        k:cord(0.032,C.ochre,{s*0.58,0.22,0, s*0.58,1.44,0, s*0.35,1.68,0, 0,1.68,0})
    end
    k:ball(0,1.74,0,0.075,C.ochre)
    Lost.rollkoffer(k:at(-0.25,0.237,0,-12))
    if k.detail==0 then Lost.rucksack(k:at(0.26,0.237,0,16)) end
end

local function newspapers(k)
    Cargo.sackkarre(k:at(-0.32,0,0.04))
    for i=0,2 do Yard.papierschnur(k:at(-0.32,0.038+i*0.232,0.11)) end
    if k.detail>0 then return end
    Yard.papierschnur(k:at(0.19,0,-0.05,-13))
    Coffee.zeitung(k:at(0.18,0.232,-0.05,-7))
end

local function washday(k,item)
    if item.seed%3==0 then Balcony.teppichstange(k:at(-0.24,0,0))
    else Balcony.waeschestaender(k:at(-0.24,0,0)) end
    if k.detail==0 then Balcony.wollkorb(k:at(0.49,0,0.05,16)) end
end

local function potting(k)
    Garden.schlauchwagen(k:at(-0.47,0,0,16))
    Garden.erdsack(k:at(0.14,0,0,-5))
    if k.detail>0 then return end
    Garden.topfturm(k:at(0.63,0,0.04))
    Garden.blumenkelle(k:at(0.14,0.167,0,59))
end

local function landing(k)
    Cargo.fassdaube(k:at(-0.53,0,0))
    Fishery.spierboje(k:at(0.58,0,0))
    if k.detail>0 then return end
    Cargo.segelsack(k)
    Fishery.fender(k:at(0.13,0.023,0.35,7))
end

-- The heavy cases stand flush on the falling forecourt, with the set list on the paving in front of them.
local function soundcheck(k,item)
    k = incline(k,item)
    Live.gitarrenkoffer(k:at(-0.54,0,-0.07,-8))
    Live.verstaerker(k:at(0.025,0,-0.05))
    if k.detail>0 then return end
    Live.plattenkiste(k:at(0.59,0,0.08,14))
    Live.setliste(k:at(-0.49,-0.0015,0.24,84))
end

local function bench(k)
    for s=-1,1,2 do Garage.bock(k:at(s*0.62,0,0,90)) end
    k:box(0,0.76,0,1.9,0.084,0.92,C.wood)
end

local function welding(k,item)
    bench(k)
    if k.detail>0 then return end
    Tools.werkzeugkasten(k:at(-0.56,0.802,-0.13,-5))
    Garage.schweissschirm(k:at(0.64,0.802,0.04,18))
    Lost.handschuh(k:at(0.28,0.802,0.22,-14))
    if item.seed%2==0 then
        Lost.pausenradio(k:at(0.11,0.802,-0.31))
    else
        Garage.kabeltrommel(k:at(-0.15,0,0))
    end
end

local function dispatch(k,item)
    Cargo.holzpalette(k)
    Cargo.frachtplombe(k:at(0,0.152,0))
    if k.detail>0 then return end
    if item.seed%2==0 then
        Cargo.faltplane(k:at(0,0.72,0))
    else
        Cargo.umreifung(k:at(0,0.72,0))
    end
end

-- A small harbour study drying on a table easel.
local function painting(k,item)
    bench(k)
    k:box(0,1.23,0,0.074,0.856,0.051,C.oak)
    k:box(0,0.83,0,0.46,0.056,0.55,C.oak)
    k:box(0,0.89,0.046,0.91,0.06,0.12,C.pine)
    k:box(0,1.26,0.052,0.88,0.68,0.051,C.cream)
    if k.detail>0 then return end
    Paint.face(k,0,1.1,0.08,0.82,0.29,item.seed%2==0 and C.teal or C.blue)
    k:tri(-0.25,1.21,0.084,0.07,1.21,0.084,0.07,1.53,0.084,C.coral)
    k:tri(0.1,1.21,0.084,0.32,1.21,0.084,0.1,1.48,0.084,C.ochre)
    Paint.face(k,0.02,1.16,0.085,0.61,0.068,C.navy)
    Tools.lackdose(k:at(-0.66,0.802,0.16))
    Tools.pinsel(k:at(-0.37,0.802,0.23,31))
end

local Scenes = {
    luggage = {1.28,0.7,1.82,brittle=40,draw=luggage},
    newspapers = {1.14,0.61,1.17,brittle=20,draw=newspapers},
    washday = {1.51,0.56,1.05,brittle=15,draw=washday},
    potting = {1.59,0.59,0.78,brittle=40,draw=potting},
    landing = {1.66,1.1,0.81,brittle=50,draw=landing},
    soundcheck = {1.65,0.86,1.16,brittle=40,draw=soundcheck},
    welding = {1.9,0.92,1.19,brittle=80,draw=welding},
    dispatch = {1.16,0.71,1.11,brittle=40,draw=dispatch},
    painting = {1.9,0.92,1.66,brittle=30,draw=painting},
}

local trades = {
    hotel="luggage", publisher="newspapers", nightclub="soundcheck", ["painting studio"]="painting",
    ["sculpture studio"]="welding", ["textile studio"]="washday", ["garden co-op"]="potting",
    ["cotton mill"]="dispatch", ["wire mill"]="dispatch", ["freight terminal"]="dispatch",
    ["bonded warehouse"]="dispatch",
}

function Scenes.choose(b,seed)
    local p = b.frontage
    if not p.brand and seed%5<2 and p.kind~="painting studio" then return end
    if trades[p.kind] then return trades[p.kind] end
    if b.style=="quay" then return "landing" end
    if b.style=="mill" then return "welding" end
    if b.style=="estate" or b.style=="tenement" then return "washday" end
    if b.style=="luxury" and seed%3==0 then return "potting" end
    if p.kind=="offices" and seed%3==0 then return "newspapers" end
end

return Scenes
