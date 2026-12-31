local M = require("games.linden.scenery.materials")
local Surface = require("games.linden.klint.airport.airfield.surface")
local Parts = require("games.linden.klint.airport.airfield.fleet.parts")
local Chassis = require("games.linden.klint.airport.airfield.fleet.chassis")
local ivory,dusty,red = M.iron+0xbdb9a9,M.iron+0x9d9786,M.iron+0x9e3024
local back,front,axis = -4.18,1.66,2.24
local wide,tall = 1.2,1.12

-- An oval barrel with dished ends. Between them the lower facets carry road dust, and one
-- facet on each side a painted band.
local function barrel(k)
    local steps = ({[0]=24,16,8})[k.detail]
    local rows,colors = {},{}
    local dish = {{0,0},{0.03,0.55},{0.1,0.83},{0.2,0.95},{0.32,1}}
    if k.detail>0 then dish = {{0,0},{0.08,0.8},{0.3,1}} end
    local function ring(z,scale)
        local row,tip = {},scale==0 and {0,axis,z}
        for i=1,steps do
            local a = (2*i-1)*math.pi/steps
            row[i] = tip or {wide*scale*math.cos(a),axis+tall*scale*math.sin(a),z}
        end
        row[steps+1] = row[1]
        rows[#rows+1] = row
    end
    for _,p in ipairs(dish) do ring(back+p[1],p[2]) end
    for i=#dish,1,-1 do ring(front-dish[i][1],dish[i][2]) end
    for i=1,steps do
        local a = 2*i*math.pi/steps
        colors[i] = math.sin(a)<-0.6 and dusty or math.abs(math.sin(a))<1e-6 and red or ivory
    end
    local first,last = #dish,#rows-#dish+1
    Surface.smooth(k,38,function()
        Surface.skin(k,{unpack(rows,1,first)},ivory)
        Surface.skin(k,{unpack(rows,first,last)},colors)
        Surface.skin(k,{unpack(rows,last)},ivory)
    end)
end

-- Steel hoops hold the barrel on its saddles.
local function saddles(k)
    for _,z in ipairs({-3.5,-1.27,0.96}) do
        k:box(0,1.16,z,1.5,0.28,0.13,Parts.iron)
        if k.detail==0 then
            local points = {}
            for i=0,20 do
                local a = i*math.pi/10
                points[#points+1] = {(wide+0.012)*math.cos(a),axis+(tall+0.012)*math.sin(a)}
            end
            local rows = {{},{}}
            for i,p in ipairs(points) do
                rows[1][i],rows[2][i] = {p[1],p[2],z-0.04},{p[1],p[2],z+0.04}
            end
            Surface.smooth(k,38,function() Surface.skin(k,rows,Parts.steel) end)
        end
    end
end

-- Walkway with a folding rail, and one domed manhole for each chamber.
local function crown(k)
    k:box(0,3.385,-1.27,0.66,0.03,4.9,Parts.iron)
    for side=-1,1,2 do k:box(side*0.36,3.4,-1.27,0.03,0.09,4.96,Parts.zinc) end
    Parts.rail(k,0.017,Parts.steel,{0.4,3.4,-3.6, 0.4,3.62,-3.5, 0.4,3.62,0.9, 0.4,3.4,1.0})
    if k.detail>0 then return end
    for i=-1,1 do k:post(0,3.4,-1.27+1.75*i,0.25,0.1,Parts.zinc,0.2,10) end
end

-- The delivery cabinet under the barrel: meter behind a shutter, hose in an open tray with its nozzle hung up.
local function cabinet(k,side)
    local z = 0.32
    k:box(side*0.92,1.36,z,0.56,0.56,1.7,Parts.iron)
    k:box(side*1.21,1.1,z,0.07,0.04,1.74,Parts.zinc)
    k:box(side*1.21,1.65,z,0.07,0.04,1.74,Parts.zinc)
    Parts.shutter(k,side,1.205,-0.13,1.125,0.76,0.5,Parts.zinc)
    local coil = k:at(side*1.2,1.375,0.74,side*90)
    if k.detail>0 then return coil:rod(0,0,0,0,0,0.05,0.25,Parts.rubber,8) end
    Surface.turn(coil,0,0,0,{{0,0.255},{0.045,0.23,Parts.rubber},{0.012,0.205,Parts.seal},{0.045,0.175,Parts.rubber},
        {0.012,0.145,Parts.seal},{0.03,0.11,Parts.rubber},{0.01,0,Parts.iron}},14)
    k:cord(0.03,Parts.rubber,{side*1.22,1.15,0.74, side*1.25,1.15,0.98, side*1.25,1.24,1.06})
    k:tube(side*1.25,1.24,1.06,side*1.25,1.48,1.06,0.035,0.024,6,Parts.iron)
    k:cord(0.012,Parts.steel,{side*1.25,1.28,1.1, side*1.25,1.34,1.14, side*1.25,1.46,1.12})
    k:box(side*1.235,1.52,1.08,0.07,0.05,0.12,Parts.steel)
    Parts.worn(k,side,1.249,{{1.65,-0.1,0.22,0.013,2},{1.1,0.66,0.3,0.014,-2}})
end

local function tail(k)
    Chassis.tail(k,back-0.09)
    k:box(0,1.105,back+0.28,2.2,0.05,0.46,Parts.iron)
    if k.detail>0 then return end
    for _,x in ipairs({-0.62,-0.34}) do
        Parts.rail(k,0.017,Parts.steel,{x,1.06,back+0.08, x,1.1,back-0.05, x,3.3,back-0.05, x,3.58,back+0.12, x,3.4,back+0.6})
    end
    for i=0,7 do k:rod(-0.62,1.26+i*0.28,back-0.05,-0.34,1.26+i*0.28,back-0.05,0.015,Parts.steel,3) end
    -- Outlet valves with hand wheels below the dished end.
    for _,x in ipairs({0.3,0.72}) do
        k:rod(x,1.2,back+0.4,x,1.2,back+0.02,0.06,Parts.zinc,8)
        k:rod(x,1.2,back+0.02,x,1.2,back-0.04,0.078,red,8)
        k:rod(x,1.26,back+0.14,x,1.34,back+0.14,0.045,red,6)
    end
end

local function beacons(k)
    for side=-1,1,2 do Parts.beacon(k,side*0.8,3.13,3.6,0xb2661a) end
end

return {
    paint=ivory, trim=Parts.iron,
    draw=function(k)
        Chassis.lorry(k)
        barrel(k)
        saddles(k)
        crown(k)
        tail(k)
        beacons(k)
        for side=-1,1,2 do cabinet(k,side) end
    end,
    distant=function(k)
        barrel(k)
        Chassis.rails(k)
        k:box(0,1.36,0.32,2.44,0.56,1.7,Parts.iron)
        k:box(0,3.41,-1.27,0.75,0.09,4.96,Parts.iron)
    end,
}
