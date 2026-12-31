local M = require("games.linden.scenery.materials")
local Paint = require("games.linden.scenery.traces.paint")
local Live = require("games.linden.scenery.traces.models.live")
local Finch = {}
local gold,opal = M.lacquer+0xc59b5d,0x01ffdda3
local green,ebony = M.lacquer+0x15413e,M.lacquer+0x221f23
local bar,deck = -4.05,4.4
local barWidth,deckWidth = 4.4,3.6
local lounges = {{-1,-3.2},{1,-3.2},{1,-14.8},{-1,-9,true}}

-- The sofa by the dance floor has an uninterrupted view across the parquet.
local function lounge(site,s,z,open)
    site:place("eigenheim_samtsofa",{x=s*5.84,z=z,yaw=-s*90,lift=0.01})
    site:place("klint_wohn_beistelltisch",{x=s*4.55,z=z,lift=0.01})
    site:place("kneipe_windlicht",{x=s*4.66,z=z,lift=0.567})
    for t=-1,1,2 do
        site:place("restaurant_glas",{x=s*4.44,z=z+t*0.15,lift=0.567})
        if not open then
            site:place("klint_wohn_sessel",{x=s*3.35,z=z+t*0.9,yaw=s*(90+t*33),lift=0.01})
        end
    end
end

function Finch.furnish(site)
    for _,pair in ipairs(lounges) do lounge(site,unpack(pair)) end
    site:place("klint_bild_nacht",{x=6.94,z=-8.18,lift=1.27,yaw=-90})
    site:place("klint_bild_regen",{x=6.94,z=-9.82,lift=1.27,yaw=-90})
    site:row("moewenhof_plattenspieler",{x=deck,z=-9.56,lift=1.02,yaw=90,count=2,dz=1.12})
    site:row("kneipe_barhocker",{x=bar-1.38,z=-13.85,lift=0.01,yaw=180,count=3,dx=1.38})
    for i,id in ipairs({"pizzeria_rotwein","kneipe_sanddorn","kneipe_roter_priel"}) do
        local x = bar+(i-2)*1.38
        site:row(id,{x=x-0.44,z=-17.56,lift=1.02,count=5,dx=0.22})
        site:row("restaurant_glas",{x=x-0.3,z=-17.6,lift=1.58,count=4,dx=0.2})
        site:row("restaurant_flasche",{x=x-0.39,z=-17.6,lift=2.14,count=4,dx=0.26})
    end
end

function Finch.solids(solid)
    solid(bar,-14.8,barWidth,0.84,1.02)
    solid(bar,-17.63,barWidth,0.62,2.7)
    solid(deck,-9,0.84,deckWidth,1.02)
end

-- Brass ribs pick up the alternating folds of a velvet shell above each sofa.
local function shell(k)
    local x,y,z = 1.64,0.57,0.02
    for i=1,12 do
        local a = math.rad(18+i*12)
        local u,v,w = 1.72*math.cos(a),1.86*math.sin(a),i%2==0 and 0.02 or 0.14
        k:tri(0,0,0.04,x,y,z,u,v,w,i%2==0 and 0x23665c or 0x174742)
        k:rod(x,y,z,u,v,w,0.019,gold)
        if i%2==1 then k:rod(0,0,0.04,u,v,w,0.014,gold) end
        x,y,z = u,v,w
    end
    k:box(0,0.15,0.063,0.12,0.26,0.146,gold)
    k:post(0,0,0.18,0.08,0.36,gold,0.18)
    k:ball(0,0.44,0.18,0.14,opal)
end

-- The glass drops and the radial walnut inlay share one centre.
local function ballroom(k,brand)
    k:post(0,0.01,0,3.3,0.006,gold,nil,32)
    k:post(0,3.32,0,0.054,0.43,gold)
    k:post(0,3.25,0,1.24,0.07,M.lacquer+brand.color,nil,16)
    k:post(0,3.19,0,1.26,0.06,gold,nil,16)
    k:post(0,2.84,0,0.62,0.35,opal,nil,16)
    k:post(0,2.78,0,0.66,0.06,gold,nil,16)
    local x,z = 3.22,0
    for i=1,32 do
        local a = i*math.pi/16
        local u,v = 3.22*math.cos(a),3.22*math.sin(a)
        k:tri(0,0.019,0,u,0.019,v,x,0.019,z,M.planks+(i%2==0 and 0x815439 or 0x966746))
        if k.detail==0 then
            k:post(u*0.34,2.9-i%2*0.14,v*0.34,0.068,0.29+i%2*0.14,opal,0.107)
        end
        x,z = u,v
    end
    k:post(0,0.019,0,0.27,0.005,M.lacquer+brand.ink,nil,16)
end

local function counter(k,w)
    k:bevel(0,0.48,0,w-0.18,0.94,0.69,green,0.12,0.03,true)
    k:bevel(0,0.98,0,w,0.08,0.84,ebony,0.11,0.016,true)
    k:box(0,0.93,0.36,w-0.22,0.042,0.04,gold)
    if k.detail>0 then return end
    local n = math.floor(w*3)
    for i=-n,n do k:box(i*0.15,0.54,0.35,0.02,0.69,0.026,gold) end
    Paint.face(k,w*0.37,0.983,0.422,0.12,0.006,0xab8254,4)
    Paint.face(k,w*0.36,0.972,0.422,0.064,0.004,0x96693f,-3)
    Paint.face(k,-w*0.17,0.997,0.422,0.092,0.008,0xab8254,-7)
end

-- Twin turntables flank a mixer, with the controls facing the booth.
local function booth(k)
    counter(k,deckWidth)
    for s=-1,1,2 do
        local x = s*1.53
        k:box(x,1.26,0,0.32,0.48,0.34,ebony)
        k:rod(x,1.19,0.17,x,1.19,0.19,0.119,gold,12)
        k:rod(x,1.19,0.19,x,1.19,0.21,0.096,0x141619,12)
        k:rod(x,1.39,0.17,x,1.39,0.19,0.047,gold,8)
    end
    k:box(0,1.059,0,0.46,0.078,0.4,0x35312d)
    if k.detail>0 then return end
    for i=-2,2 do
        k:box(i*0.08,1.1,-0.05,0.013,0.005,0.21,ebony)
        k:box(i*0.08,1.11,i%3*0.048-0.09,0.047,0.017,0.024,gold)
        k:post(i*0.08,1.1,0.123,0.018,0.028,i%2==0 and opal or green)
    end
    Live.plattenkiste(k:at(1.09,1.02,0,180))
    Live.setliste(k:at(-1.08,1.02,0,173))
end

local function cocktails(k)
    counter(k,barWidth)
    k:box(0,0.49,-2.83,barWidth,0.96,0.62,green)
    k:box(0,1.83,-3.08,barWidth,1.74,0.12,M.glass+0x775d45)
    for i=0,3 do
        k:post((i-1.5)*1.38,1.02,-2.62,0.023,1.62,gold)
        k:box(0,0.99+i*0.56,-2.83,barWidth,0.06,0.62,gold)
        k:box(0,0.96+i*0.56,-2.516,barWidth-0.1,0.021,0.025,opal)
    end
    if k.detail>0 then return end
    for i=-1,1 do
        local x = i*1.38
        k:post(x,1.02,0.18,0.049,0.007,gold)
        k:post(x,1.027,0.18,0.009,0.105,0xe5ddd4)
        k:post(x,1.132,0.18,0.021,0.059,0xf4dbb5,0.082,10)
        k:post(x,1.191,0.18,0.074,0.004,i==0 and 0xcd6441 or 0xcf903c,nil,10)
        k:ball(x+0.052,1.2,0.18,0.018,0x98253b)
    end
    k:post(0.69,1.02,-0.14,0.047,0.19,0xaca99f,0.068,10)
    k:post(0.69,1.21,-0.14,0.069,0.06,gold,0.035,10)
    k:post(0.69,1.27,-0.14,0.036,0.03,0xaca99f)
end

function Finch.draw(k,p)
    for _,pair in ipairs(lounges) do shell(k:at(pair[1]*6.99,1.32,pair[2],-90*pair[1])) end
    ballroom(k:at(0,0,-9),p.brand)
    booth(k:at(deck,0,-9,-90))
    cocktails(k:at(bar,0,-14.8))
end

function Finch.lights(lamp)
    for s=-1,1,2 do lamp(s*5.1,2.1,-3.2,5.9,0xffcf93,1.17) end
    lamp(0,2.55,-9,8.4,0xffdda3,1.47)
    lamp(bar,2.21,-16.2,6.6,0xffb060,1.52)
    lamp(5.1,2.1,-14.8,5.9,0xffcf93,1.17)
end

return Finch
