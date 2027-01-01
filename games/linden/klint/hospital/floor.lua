local C = require("games.linden.klint.hospital.clinical")
local S = require("games.linden.klint.hospital.support")
local Mount = require("games.linden.klint.hospital.mount")
local Storeys = require("games.linden.klint.hospital.storeys")
local Lift = require("games.linden.klint.hospital.lift")
local OnCall = require("games.linden.klint.hospital.oncall")
local wall = require("games.linden.klint.hospital.partition")
local station = require("games.linden.klint.hospital.station")
local Furnish = require("games.linden.klint.hospital.furnish")
local Rail = require("games.linden.klint.fitout.rail")
local white,steel = 0xe9e6da,0xa9b0ae
local rooms = {
    [0]={{"CT",C.scan},{"Trauma 1",C.theatre},{"Trauma 2",C.exam},{"X-Ray",C.radiology},
        {"Triage",C.exam},{"Exam",C.exam}},
    {{"Sterile",C.lab},{"Theatre 1",C.theatre},{"Theatre 2",C.theatre},{"Pre-op",C.exam},
        {"Recovery A",C.ward},{"Recovery B",C.ward}},
    {{"Isolation",C.isolation},{"ICU 1",C.ward},{"ICU 2",C.ward},{"ICU 3",C.ward},
        {"Observation",C.ward},{"Step-down",C.ward}},
    {{"Follow-up",S.office},{"Dressings",C.infusion},{"Orthotics",C.lab},{"Gait lab",C.therapy},
        {"Rehab",C.therapy},{"Discharge",S.meeting}},
    {{"Dialysis",C.infusion},{"Infusion",C.infusion},{"Blood lab",C.lab},{"Imaging",C.scan},
        {"Physio",C.therapy},{"Rehab",C.therapy}},
    {{"Planning",S.meeting},{"Conference",S.meeting},{"Training",S.meeting},{"Board",S.meeting},
        {"Staff room",S.pantry},{"On call",OnCall.furnish}},
}

-- The name faces the corridor above a steel frame. Cap rails run from the frame to the next corner.
local function doorway(b,x,z,length,yaw,name,private)
    local side = math.abs(yaw)==90
    local width = private and 1.52 or 2.12
    local segment = (length-width)/2
    local u,v = math.sin(math.rad(yaw)),math.cos(math.rad(yaw))
    local dir = side and u or v
    local line,at = side and x or z,side and z or x
    for s=-1,1,2 do
        local middle = at+s*(segment+width)/2
        if side then wall(b,x,middle,0.18,segment) else wall(b,middle,z,segment,0.18) end
        if segment>1 then
            Rail(b,side,line+dir*0.09,middle-segment/2+0.14,middle+segment/2-0.14,dir,b.color)
        end
        b:box(x+(side and 0 or s*width/2),1.24,z+(side and s*width/2 or 0),0.07,2.48,0.25,steel,yaw)
    end
    if not private then
        local w = at+dir*(width/2+0.5)
        b:prop("krankenhaus_spender",side and line+dir*0.1 or w,side and w or line+dir*0.1,yaw,1.27)
    end
    b:door(x,z,width,yaw,private and "privacy" or "clinic")
    b:wall(x,3.21,z,side and 0.18 or width,1.5,side and width or 0.18,white)
    b:box(x,2.5,z,width+0.07,0.07,0.25,steel,yaw)
    b:box(x+u*0.11,2.76,z+v*0.11,width+0.07,0.36,0.05,b.color,yaw)
    b:sign(name,x+u*0.139,2.76,z+v*0.139,math.min(0.19,1.75*width/#name),yaw)
end

-- A pair of troffers sits flush in the ceiling grid.
local function lamp(b,x,z,power)
    b:box(x,3.918,z,2.5,0.03,0.64,0xc9cbc5)
    for s=-1,1,2 do b:box(x+s*0.61,3.9,z,1.17,0.012,0.56,0x01fff7e6) end
    b:light(x,3.56,z,8.45,0xfff5df,power or 0.89)
end

-- Two extra side entrances let ambulance crews bypass the public corridor.
local function ends(b,plan)
    for i,r in ipairs({{0,10},{10,20},{26,37},{37,48},{0,11},{11,22}}) do
        local x = (r[1]+r[2])/2
        local south = i>4
        local z = south and 40 or 5
        local room = plan[i]
        doorway(b,x,south and 35 or 10,r[2]-r[1],south and 180 or 0,room[1])
        if r[2]<48 and r[2]~=20 then wall(b,r[2],z,0.18,10) end
        lamp(b,x,z)
        local side = i%2==1 and 1 or -1
        room[2](b,x,z,Mount.new(b,x+side*((r[2]-r[1])/2-0.1),z,-side*90))
    end
    lamp(b,23,5)
    if b.floor==0 then
        doorway(b,20,5,10,90,"Trauma 1")
        doorway(b,26,5,10,-90,"Trauma 2")
        for s=-1,1,2 do b:prop("krankenhaus_spender",23+2.89*s,7.6,-s*90,1.27) end
    else
        for _,x in ipairs({20,26}) do wall(b,x,5,0.18,10) end
        S.desk(b,23,4)
        b:prop("krankenhaus_gruenpflanze",23,8.64)
    end
end

local function wings(b)
    local west = {{"Office",S.office},{"Consult",S.meeting},{"Lockers",S.locker}}
    local east = {{"Family",S.lounge},{"Laboratory",C.lab},{"Break room",S.pantry}}
    if b.floor==5 then
        west[1][1] = "Director"
        east = {{"Finance",S.office},{"Records",S.office},{"Personnel",S.office}}
    end
    for i,r in ipairs({{13,19},{19,25},{25,32}}) do
        local z = (r[1]+r[2])/2
        for _,x in ipairs({5,43}) do
            local room = x==5 and west[i] or east[i]
            doorway(b,x==5 and 10 or 38,z,r[2]-r[1],x==5 and 90 or -90,room[1],room[2]~=C.lab)
            if i==1 then wall(b,x,r[1],10,0.18) end
            wall(b,x,r[2],10,0.18)
            lamp(b,x,z)
            room[2](b,x,z,Mount.new(b,x,r[1]+0.1,0))
        end
    end
end

return function(b)
    local storey = Storeys[b.floor]
    b.color = storey[2]
    ends(b,rooms[b.floor])
    wings(b)
    for _,x in ipairs({18,22,26,30}) do wall(b,x,18.5,0.18,5) end
    wall(b,24,21,12,0.18)
    for i,name in ipairs({"WC","WC  /  Accessible","Staff WC"}) do
        local x = 16+i*4
        doorway(b,x,16,4,180,name,true)
        S.washroom(b,x)
    end
    b:box(24,2.45,21.13,9.3,1.26,0.15,b.color)
    b:sign(b.floor.."     "..storey[1],24,2.45,21.22,0.38,0)
    S.desk(b,24,25.24)
    station(b)
    for _,x in ipairs({13,24,35}) do
        lamp(b,x,13,1.3)
        lamp(b,x,31.25,1.3)
        b:box(x,0.004,13,9,0.008,0.12,b.color)
    end
    for _,x in ipairs({11,37}) do
        b:box(x,0.004,22.5,0.12,0.008,18.85,b.color)
        lamp(b,x,21.5,1.3)
    end
    lamp(b,24,25.24,1.3)
    for _,x in ipairs({27,34,42}) do lamp(b,x,40) end
    if b.floor==0 then
        S.lobby(b,Storeys)
        Furnish.lobby(b)
    elseif b.floor<=2 then
        -- Keep the inpatient rooms on the storeys supported by the rest interaction.
        wall(b,35,40,0.18,10)
        for i,x in ipairs({28.5,41.5}) do
            doorway(b,x,35,13,180,(b.floor==1 and "Surgical " or "Medical ")..i)
            C.ward(b,x,40,Mount.new(b,i==1 and 34.9 or 35.1,40,i==1 and -90 or 90))
        end
    else
        for _,x in ipairs({27,41}) do S.seating(b,x,40) end
        b:prop("klint_bild_reede",22.12,40,90,1.45)
        b:prop("krankenhaus_gruenpflanze",34,43.42)
    end
    Furnish.waiting(b)
    Lift.build(b)
end
