local M = require("games.linden.scenery.materials")
local Live = require("games.linden.scenery.traces.models.live")
local mixer = require("games.linden.klint.clubs.mixer")
local cocktails = require("games.linden.klint.clubs.cocktails")
local Trim = require("games.linden.klint.clubs.trim")
local Foyer = require("games.linden.klint.clubs.finch.foyer")
local Walls = require("games.linden.klint.clubs.finch.walls")
local Ceiling = require("games.linden.klint.clubs.finch.ceiling")
local Finch = {}
local gold,opal = M.lacquer+0xc59b5d,0x01ffdda3
local green,ebony = M.lacquer+0x15413e,M.lacquer+0x221f23
local bar,deck = -4.05,4.4
local barWidth,deckWidth = 4.4,3.6
local walnut = M.lacquer+0x33231d
-- Stock on the back bar from the lowest shelf up: {product, x from the middle, z from the shelf's centre line, yaw}.
-- Wine and beer stand within reach, glasses at eye level and slow sellers on top.
local stock = {
    {lift=1.02,
        {"pizzeria_rotwein",-1.87,-0.08,-7},{"pizzeria_rotwein",-1.71,-0.06,9},{"pizzeria_rotwein",-1.8,0.1,3},
        {"kneipe_wasserglas",-1.27,-0.07},{"kneipe_wasserglas",-1.16,-0.06,40},{"kneipe_wasserglas",-1.05,-0.07,15},
        {"kneipe_wasserglas",-1.21,0.05,70},{"kneipe_wasserglas",-1.1,0.05,25},
        {"eigenheim_obstschale",-0.16,0.03,28},{"restaurant_flasche",0.36,-0.07,-11},
        {"kneipe_sanddorn",0.93,-0.09,5},{"kneipe_sanddorn",1.03,-0.07,-12},{"kneipe_sanddorn",0.97,0.05,8},
        {"kneipe_roter_priel",1.55,-0.08,-6},{"kneipe_roter_priel",1.66,-0.08,14},{"kneipe_roter_priel",1.78,-0.06,-3},
        {"kneipe_roter_priel",1.7,0.06,-17},
    },
    {lift=1.58,
        {"restaurant_glas",-1.86,-0.07},{"restaurant_glas",-1.74,-0.07,30},{"restaurant_glas",-1.62,-0.07,75},
        {"restaurant_glas",-1.8,0.05,50},{"restaurant_glas",-1.68,0.05,10},{"pizzeria_rotwein",-1.02,-0.05,-14},
        {"restaurant_flasche",-0.42,-0.06,7},{"pizzeria_rotwein",-0.23,-0.07,-9},
        {"restaurant_glas",0.24,-0.05,20},{"restaurant_glas",0.37,-0.06,65},{"restaurant_glas",0.31,0.06},
        {"kneipe_windlicht",1.02,0.02,18},
        {"restaurant_glas",1.52,-0.07,35},{"restaurant_glas",1.64,-0.07},{"restaurant_glas",1.76,-0.06,80},
        {"restaurant_glas",1.7,0.06,15},
    },
    {lift=2.14,
        {"restaurant_flasche",-1.8,-0.05,10},{"restaurant_flasche",-1.61,-0.07,-8},{"pizzeria_rotwein",-1.02,-0.05,4},
        {"pizzeria_rotwein",-0.12,-0.07,-5},{"pizzeria_rotwein",0.03,-0.06,12},{"pizzeria_rotwein",-0.05,0.09,2},
        {"restaurant_flasche",1.12,-0.06,-13},{"pizzeria_rotwein",1.62,-0.06,8},{"pizzeria_rotwein",1.77,-0.07,-10},
    },
}
local lounges = {{-1,-3.2},{1,-3.2},{1,-14.8},{-1,-9,true}}

-- The sofa by the dance floor has an uninterrupted view across the parquet.
local function lounge(site,s,z,open)
    site:place("lichtflut_sofa",{x=s*5.84,z=z,yaw=-s*90,lift=0.01})
    site:place("klint_wohn_beistelltisch",{x=s*4.55,z=z,lift=0.01})
    site:place("kneipe_windlicht",{x=s*4.66,z=z,lift=0.567})
    for t=-1,1,2 do
        site:place("restaurant_glas",{x=s*4.44,z=z+t*0.15,lift=0.567})
        if not open then
            site:place("ironhook_armchair_chestnut",{x=s*3.35,z=z+t*0.9,yaw=s*(t*33-90),lift=0.01})
        end
    end
end

function Finch.furnish(site)
    Foyer.furnish(site)
    for _,pair in ipairs(lounges) do lounge(site,unpack(pair)) end
    site:place("klint_bild_nacht",{x=6.9585,z=-8.18,lift=1.416,yaw=-90})
    site:place("klint_bild_regen",{x=6.9585,z=-9.82,lift=1.416,yaw=-90})
    site:row("moewenhof_plattenspieler",{x=deck,z=-9.56,lift=1.02,yaw=90,count=2,dz=1.12})
    site:row("kneipe_barhocker",{x=bar-1.38,z=-13.85,lift=0.01,yaw=180,count=3,dx=1.38})
    for _,shelf in ipairs(stock) do
        for _,item in ipairs(shelf) do
            local id,x,z,yaw = unpack(item)
            site:place(id,{x=bar+x,z=-17.6+z,yaw=yaw,lift=shelf.lift})
        end
    end
end

function Finch.solids(solid)
    Foyer.solids(solid)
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
        k:tri(0,0,0.04,x,y,z,u,v,w,M.wear+(i%2==0 and 0x23665c or 0x174742))
        k:rod(x,y,z,u,v,w,0.019,gold,6)
        if i%2==1 then k:rod(0,0,0.04,u,v,w,0.014,gold,6) end
        x,y,z = u,v,w
    end
    k:bevel(0,0.15,0.063,0.12,0.26,0.146,gold,0.026)
    k:post(0,0,0.18,0.08,0.36,gold,0.18)
    k:oval(0,0.44,0.18,0.14,0.15,0.14,k.detail==0 and 14 or 8,opal)
end

-- The glass drops and the radial walnut inlay share one centre.
local function ballroom(k,brand)
    local n = k.detail==0 and 48 or 24
    k:post(0,0.01,0,3.3,0.006,gold,nil,n)
    k:post(0,3.32,0,0.054,0.43,gold)
    k:post(0,3.25,0,1.24,0.07,M.lacquer+brand.color,nil,16)
    k:post(0,3.19,0,1.26,0.06,gold,nil,16)
    k:post(0,2.84,0,0.62,0.35,opal,nil,16)
    k:post(0,2.78,0,0.66,0.06,gold,nil,16)
    local x,z = 3.22,0
    for i=1,n do
        local a = i*2*math.pi/n
        local u,v = 3.22*math.cos(a),3.22*math.sin(a)
        k:tri(0,0.019,0,u,0.019,v,x,0.019,z,M.planks+(i%2==0 and 0x815439 or 0x966746))
        if k.detail==0 and i%2==0 then
            local y = 2.92-i%4*0.07
            k:post(u*0.34,y,v*0.34,0.058,3.19-y,opal,0.087,8)
            k:post(u*0.34,y-0.084,v*0.34,0.008,0.084,opal,0.058,8)
        end
        x,z = u,v
    end
    k:post(0,0.019,0,0.27,0.005,M.lacquer+brand.ink,nil,16)
end

local function counter(k,w)
    k:bevel(0,0.48,0,w-0.18,0.94,0.69,green,0.12,0.03,true)
    k:bevel(0,0.98,0,w,0.08,0.84,ebony,0.11,0.016,true)
    k:rod(0.15-w/2,0.93,0.35,w/2-0.15,0.93,0.35,0.022,gold,8)
    if k.detail>0 then return end
    local n = math.floor(w*3)
    for i=-n,n do k:post(i*0.15,0.195,0.345,0.012,0.69,gold) end
end

-- Twin turntables flank a mixer, with the controls facing the booth.
local function booth(k)
    counter(k,deckWidth)
    for s=-1,1,2 do
        local x = s*1.53
        k:bevel(x,1.26,0,0.32,0.48,0.34,ebony,0.033,0.017,true)
        k:rod(x,1.19,0.17,x,1.19,0.19,0.119,gold,12)
        k:rod(x,1.19,0.19,x,1.19,0.21,0.096,0x141619,12)
        k:rod(x,1.39,0.17,x,1.39,0.19,0.047,gold,8)
    end
    mixer(k:at(0,1.02,0),0.46,ebony,gold,opal)
    if k.detail>0 then return end
    Live.plattenkiste(k:at(1.09,1.02,0,180))
    Live.setliste(k:at(-1.08,1.02,0,173))
end

-- Dark boards carry a narrow brass edge. A fine line of light runs just below each one.
local function cabinet(k)
    counter(k,barWidth)
    k:bevel(0,0.49,-2.83,barWidth,0.96,0.62,green,0.046,0.015,true)
    k:box(0,1.83,-3.075,barWidth-0.02,1.74,0.12,M.glass+0x775d45)
    for i=0,3 do
        k:post((i-1.5)*1.38,1.02,-2.62,0.023,1.62,gold)
        local y = 0.99+i*0.56
        k:bevel(0,y,-2.83,barWidth,0.06,0.62,walnut,0.038,0.009,true)
        k:box(0,y,-2.519,barWidth-0.08,0.02,0.006,gold)
        k:box(0,y-0.0345,-2.517,barWidth-0.1,0.007,0.008,opal)
    end
    if k.detail==0 then cocktails(k:at(0,1.02,0)) end
end

function Finch.draw(k,p)
    Trim.salon(k,green)
    Ceiling.draw(k)
    Walls.draw(k)
    Foyer.draw(k)
    for _,pair in ipairs(lounges) do shell(k:at(pair[1]*6.99,1.32,pair[2],-90*pair[1])) end
    ballroom(k:at(0,0,-9),p.brand)
    booth(k:at(deck,0,-9,-90))
    cabinet(k:at(bar,0,-14.8))
end

function Finch.lights(lamp)
    for s=-1,1,2 do lamp(s*5.1,2.1,-3.2,5.9,0xffcf93,1.17) end
    lamp(0,2.55,-9,8.4,0xffdda3,1.47)
    lamp(bar,2.21,-16.2,6.6,0xffb060,1.52)
    lamp(5.1,2.1,-14.8,5.9,0xffcf93,1.17)
end

return Finch
