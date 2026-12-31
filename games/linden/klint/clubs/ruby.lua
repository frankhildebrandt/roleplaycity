local M = require("games.linden.scenery.materials")
local Paint = require("games.linden.scenery.traces.paint")
local Live = require("games.linden.scenery.traces.models.live")
local Seating = require("games.linden.klint.hospitality.seating")
local drape = require("games.linden.klint.clubs.velvet")
local plinth = require("games.linden.klint.clubs.plinth")
local Trim = require("games.linden.klint.clubs.trim")
local Ruby = {stage={x=-4.54,z=-10,w=4.8,d=7.1,y=0.15}}
local banquettes = {-6.65,-9.85,-13.05}
local counters = {-2.3,-4.1}
local velvet,brass,amber = M.wear+0x831528,M.iron+0xc89957,0x01ffbb76

local function bar(site)
    for _,z in ipairs(counters) do
        site:place("kneipe_tresen",{x=-4.12,z=z,yaw=90,lift=0.01})
        site:place("kneipe_regal",{x=-6.55,z=z,yaw=90,lift=0.01})
        for i,id in ipairs({"kaigold","roter_priel","sanddorn","wasserglas"}) do
            site:row("kneipe_"..id,{x=-6.51,z=z-0.44,dz=0.22,count=5,yaw=90,lift=0.99+(i-1)*0.48})
        end
    end
    site:row("kneipe_barhocker",{x=-3.16,z=-4.46,count=3,dz=1.26,yaw=-90,lift=0.01})
    site:place("kneipe_zapfanlage",{x=-4.28,z=-3.2,yaw=90,lift=1.066})
    site:place("kneipe_windlicht",{x=-4.28,z=-1.85,lift=1.066})
    site:place("kneipe_knabberschale",{x=-3.81,z=-3.2,lift=0.82})
    site:row("restaurant_glas",{x=-4.28,z=-4.6,count=3,dz=0.17,lift=1.066})
    site:place("kneipe_haengelampe",{x=-4.12,z=-3.2,lift=3.75})
end

-- Leave the stage side of each table open for an uninterrupted view.
local function audience(site)
    Seating.booth(site,4.32,-2.63)
    site:place("kneipe_haengelampe",{x=4.32,z=-2.63,lift=3.75})
    for _,z in ipairs(banquettes) do
        site:place("kneipe_polsterbank",{x=5.91,z=z,yaw=-90,lift=0.01})
        site:place("kneipe_stammtisch",{x=4.87,z=z,yaw=-90,lift=0.01})
        site:place("kneipe_windlicht",{x=4.61,z=z,lift=0.786})
        site:row("restaurant_glas",{x=5.1,z=z-0.47,count=2,dz=0.94,lift=0.786})
    end
    for _,z in ipairs({-8.25,-11.45}) do
        site:place("bistrotisch",{x=2.44,z=z,lift=0.01})
        site:place("bugholzstuhl",{x=3.3,z=z,yaw=-90,lift=0.01})
        site:place("restaurant_glas",{x=2.69,z=z+0.12,lift=0.789})
        site:place("kneipe_windlicht",{x=2.21,z=z-0.08,lift=0.789})
    end
end

function Ruby.furnish(site)
    bar(site)
    audience(site)
    site:place("ton_mikro",{x=-3.48,z=-10,yaw=-90,altitude=Ruby.stage.y})
    site:place("ton_amp",{x=-3.18,z=-12.02,yaw=74,altitude=Ruby.stage.y})
    site:place("ton_keys",{x=-5.15,z=-11.88,yaw=-69,altitude=Ruby.stage.y})
    site:place("ton_mix",{x=-4.2,z=-15.65,yaw=180,lift=0.01})
    site:row("moewenhof_plattenspieler",{x=-5.62,z=-15.74,count=2,dx=2.84,yaw=180,lift=0.86})
    site:place("lichtflut_maske",{x=4.52,z=-17.53,lift=0.01})
    site:place("kneipe_barhocker",{x=4.52,z=-16.47,yaw=180,lift=0.01})
end

function Ruby.solids(solid)
    local a = Ruby.stage
    solid(a.x-2.19,a.z,0.31,a.d,3.55,a.y)
    for s=-1,1,2 do
        solid(a.x+1.67,a.z+s*3.13,0.38,0.64,3.55,a.y)
        solid(-4.2+s*1.42,-15.65,0.84,0.86,0.86)
    end
    solid(5.2,-15.05,3.32,0.27,2.01)
end

-- Draw the pleated backdrop and gather the two wings into brass tiebacks.
local function curtains(k,ink)
    local a = Ruby.stage
    drape(k,0,a.y,-2.19,a.d,3.75-a.y,0.076,18,0x831528)
    k:cord(0.033,0x01000000+ink,{-0.83,2.27,-1.98,-0.43,2.7,-1.98,0.43,2.7,-1.98,
        0.83,2.27,-1.98,0,1.18,-1.98,-0.83,2.27,-1.98,0.83,2.27,-1.98})
    k:bevel(0,3.51,1.67,a.d,0.46,0.27,velvet,0.042,0.038,true)
    drape(k,0,3.27,1.836,a.d,0.48,0.039,24,0x711323)
    k:rod(-a.d/2,3.28,1.87,a.d/2,3.28,1.87,0.021,brass,8)
    for s=-1,1,2 do
        local x = 3.13*s
        local sides = k.detail==0 and 12 or 6
        for j=-2,2 do
            local shade = j%2==0 and velvet or M.wear+0x530d21
            local u = x+j*0.066
            k:tube(x+j*0.14,a.y,1.67,u,1.4,1.67,0.136,0.078,sides,shade)
            k:tube(u,1.4,1.67,x+j*0.26-s*0.2,3.46,1.67,0.078,0.21,sides,shade)
        end
        k:loop(x,1.4,1.67,0.23,0.11,0.038,brass,false,2*sides)
        k:post(x,1.03,1.79,0.054,0.36,brass,0.012)
        k:rod(s*0.43,2.7,-1.98,0,1.18,-1.98,0.023,brass)
        k:post(s*0.43,2.7,-1.98,0.011,1.05,brass)
    end
end

-- A scraped step with inset footlights, flush enough to cross its full length.
local function stage(k,p)
    local a = Ruby.stage
    k:bevel(0,(a.y+0.01)/2,0,a.d,a.y-0.01,a.w,M.planks+0x613031,0.04,0.009,true)
    k:bevel(0,0.081,2.405,a.d-0.06,0.123,0.022,brass,0.008)
    curtains(k,p.brand.ink)
    for i=-6,6 do
        k:rod(i*0.51,0.08,2.41,i*0.51,0.08,2.424,0.039,i==-4 and 0x583f37 or amber,k.detail==0 and 12 or 6)
    end
    if k.detail>0 then return end
    for s=-1,1,2 do
        local x = s*1.95
        k:post(x,3.36,2.09,0.022,0.39,brass)
        k:tube(x,3.41,2.12,x*0.86,3.12,1.94,0.12,0.16,10,M.iron+0x251920)
        k:rod(x*0.86,3.12,1.94,x*0.85,3.1,1.93,0.128,s<0 and amber or 0x01fb5057,10)
    end
    for i=-7,7 do
        Paint.sheet(k,i*0.44,a.y+0.002,2.36-i%3*0.012,0.053+i%5*0.063,0.021,0xb87e59,i%7-3)
    end
    Live.setliste(k:at(-0.49,a.y,1.24,-6))
    Live.klinkenkabel(k:at(1.38,a.y,0.98,24))
end

function Ruby.draw(k,p)
    local a = Ruby.stage
    stage(k:at(a.x,0,a.z,90),p)
    Trim.boxes(k,banquettes)
    local enamel = M.lacquer+p.brand.color
    k:box(-6.54,2.95,-3.2,0.64,0.2,3.61,enamel)
    for _,z in ipairs(counters) do
        k:box(-3.978,0.44,z,0.021,0.47,1.58,enamel)
        k:box(-6.21,2.89,z,0.03,0.04,1.68,amber)
    end
    for s=-1,1,2 do
        local x = -4.2+s*1.42
        k:bevel(x,0.42,-15.65,0.78,0.82,0.81,M.planks+0x3c1d1b,0.035)
        k:bevel(x,0.84,-15.65,0.84,0.04,0.86,brass,0.043,0.008,true)
        k:box(x,0.72,-15.23,0.73,0.026,0.03,amber)
    end
    for s=-1,1,2 do plinth(k,4.32,-2.63+s) end
    for _,z in ipairs(banquettes) do
        plinth(k,5.91,z,90)
        k:bevel(6.895,2.18,z,0.21,1.21,0.48,brass,0.044,0.06,true)
        for i=-1,1 do
            local h = 1.06-math.abs(i)*0.33
            k:post(6.77,2.18-h/2,z+i*0.122,0.044,h,amber,nil,10)
        end
    end
    -- A folding screen hides the make-up mirror from the audience.
    for i=-1,1 do
        local leaf = k:at(5.2+i*1.1,0,-15.05,(-1)^i*11)
        leaf:bevel(0,1.01,0,1.12,2,0.06,brass,0.014)
        leaf:bevel(0,1.04,0,1.03,1.83,0.074,velvet,0.026,0.025,true)
        if i<1 and k.detail==0 then
            for _,y in ipairs({0.18,1.59}) do leaf:post(0.56,y,0,0.025,0.19,brass,nil,8) end
        end
    end
end

function Ruby.lights(lamp)
    lamp(-4.12,2.61,-3.2,6.3,0xffaf67,1.43)
    lamp(4.32,2.61,-2.63,6.2,0xffbc8b,1.13)
    lamp(-5.43,2.13,-10,5.9,0xf12539,2.29)
    -- Let the light over the bistro tables meet the booth light at the stage lip.
    lamp(2.44,2.1,-10.93,7.96,0xff9a86,1.34)
    lamp(-2.96,2.47,-15.33,6.4,0xff8872,1.34)
end

return Ruby
