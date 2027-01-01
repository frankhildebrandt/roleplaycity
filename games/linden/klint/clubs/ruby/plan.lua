-- The floor plan of Ruby Rooms in metres from the entrance. Drawing, collision and lighting share it.
local Plan = {
    stage={x=-0.7,z=-16.4,w=7.1,d=4.8,y=0.45},
    runway={x=-0.7,z=-8.5,half=0.8,tip=1.25},
    niches={-8.55,-11.85},
    cabins={-14.06,-16.42,-18.78,-21.14},
    wing={front=-16.95,back=-18.8},
    cabin={x=5.63,w=2.6,d=2.36},
}
local thick,height = 0.12,3.75
local stage,runway = Plan.stage,Plan.runway
local front = stage.z+stage.d/2
local neck = runway.z-math.sqrt(runway.tip^2-runway.half^2)
Plan.front,Plan.neck,Plan.tread = front,neck,0.3
-- The pole on the runway reaches the canopy under the high ceiling. Each one gives its place and its upper end.
Plan.poles = {{runway.x,runway.z,6.53},{stage.x,-15.6,3.75}}

-- Each partition gives its centre, width, depth, height and lower edge.
Plan.walls = {
    -- The lobby turns twice, so nobody sees the hall from the street.
    {-2.33,-0.42,thick,0.5}, {-1.965,-0.68,0.73,0.1}, {-1.6,-2.42,thick,3.48}, {1,-2.75,2.6,thick}, {2.3,-2.8,thick,0.24}, {2.3,-4.04,thick,0.24}, {-0.325,-4.1,2.55,thick},
    {-0.95,-2.75,1.3,thick,1.35,2.4}, {1.6,-4.1,1.36,thick,1.35,2.4}, {2.3,-1.65,thick,2.1,1.35,2.4}, {2.3,-3.42,thick,1,1.3,2.45},
    -- The bar, the booth and the stairs beside the coats.
    {-3.085,-1.46,2.97,thick}, {-4.785,-5.45,0.43,thick}, {-6.5,-5.45,1,thick}, {-5.5,-5.45,1,thick,1.3,2.45}, {4.65,-2.68,4.7,thick},
    {2.625,-4.1,0.65,thick}, {5.475,-4.1,3.05,thick}, {3.45,-4.1,1,thick,1.35,2.4},
    -- The dressing room lies behind the stage. A screen in the wing keeps the audience from looking in.
    {-5.6,-14.06,2.8,thick}, {-4.31,-15.5,thick,2.9}, {-4.31,-17.8,thick,1.8,1.05,2.7}, {-5.65,-17.3,thick,3.1}, {-1.43,-18.86,8.56,thick}, {-2.015,-23.56,9.97,thick}, {-1.2,-24.28,thick,1.45},
    {2.91,-17,thick,6}, {2.91,-22.35,thick,2.3}, {2.91,-20.6,thick,1.2,1.33,2.42},
}
for i=0,#Plan.cabins do
    Plan.walls[#Plan.walls+1] = {5.65,Plan.cabins[1]-i*Plan.cabin.d,2.7,thick}
end
for _,z in ipairs(Plan.cabins) do
    Plan.walls[#Plan.walls+1] = {4.31,z-0.51,thick,1.02}
    Plan.walls[#Plan.walls+1] = {4.31,z-1.66,thick,1.28,1.35,2.4}
end
for _,wall in ipairs(Plan.walls) do
    wall[5],wall[6] = wall[5] or height,wall[6] or 0
end

-- The rail around the runway doubles as a narrow table. Each piece gives its centre, length and turn in degrees.
Plan.rail = {}
local reach,start = 0.17,front+2*Plan.tread+0.02
for s=-1,1,2 do
    Plan.rail[#Plan.rail+1] = {runway.x+s*(runway.half+reach),(start+neck)/2,start-neck,90}
end
local pieces = 7
local open = math.pi-math.asin(runway.half/runway.tip)
local radius = runway.tip+reach
for i=1,pieces do
    local a = open*(2*(i-0.5)/pieces-1)
    Plan.rail[#Plan.rail+1] = {runway.x+radius*math.sin(a),runway.z+radius*math.cos(a),
        2*(radius+0.15)*math.tan(open/pieces),math.deg(a)}
end

-- Stools stand along both sides and around the tip, all facing the show. Hands on the lap stay clear of the rail.
Plan.stools = {}
local seat = reach+0.66
for s=-1,1,2 do
    for _,z in ipairs({-12.95,-11.75,-10.55}) do
        Plan.stools[#Plan.stools+1] = {runway.x+s*(runway.half+seat),z,-s*90}
    end
end
for _,degrees in ipairs({-66,-22,22,66}) do
    local a = math.rad(degrees)
    Plan.stools[#Plan.stools+1] = {runway.x+(runway.tip+seat)*math.sin(a),runway.z+(runway.tip+seat)*math.cos(a),degrees+180}
end

-- Stage and runway share one level. Two treads lead up from the hall and from the wing.
function Plan.ground(x,z)
    local u = math.abs(x-stage.x)
    if u<=stage.w/2 and math.abs(z-stage.z)<=stage.d/2 then return stage.y end
    if z>front then
        local side = math.abs(x-runway.x)
        if z<=neck and side<=runway.half or side*side+(z-runway.z)^2<=runway.tip^2 then return stage.y end
    end
    local away = math.huge
    if u<=stage.w/2 and z>front then away = z-front
    elseif x<stage.x and z>Plan.wing.back and z<Plan.wing.front then away = u-stage.w/2 end
    if away<=2*Plan.tread then return stage.y*(away<=Plan.tread and 2 or 1)/3 end
end

return Plan
