local C = require("games.linden.klint.hospital.clinical")
local S = require("games.linden.klint.hospital.support")
local M = require("games.linden.scenery.materials")
local white,teal = M.plaster+0xe5e4d8,0x125359
local floors = {
    [0]={"Emergency",0xb44234,{"CT",C.scan},{"Trauma 1",C.theatre},{"Trauma 2",C.exam},{"X-Ray",C.radiology},
        {"Triage",C.exam},{"Exam",C.exam}},
    {"Surgery",0x146e78,{"Sterile",C.lab},{"Theatre 1",C.theatre},{"Theatre 2",C.theatre},{"Pre-op",C.exam},
        {"Recovery A",C.ward},{"Recovery B",C.ward}},
    {"Critical Care",0x366184,{"Isolation",C.isolation},{"ICU 1",C.ward},{"ICU 2",C.ward},{"ICU 3",C.ward},
        {"Observation",C.ward},{"Step-down",C.ward}},
    {"Surgical Aftercare",0x52724e,{"Follow-up",S.office},{"Dressings",C.infusion},{"Orthotics",C.lab},{"Gait lab",C.therapy},
        {"Rehab",C.therapy},{"Discharge",S.meeting}},
    {"Internal Medicine",0x896445,{"Dialysis",C.infusion},{"Infusion",C.infusion},{"Blood lab",C.lab},{"Imaging",C.scan},
        {"Physio",C.therapy},{"Rehab",C.therapy}},
    {"Administration",0x725376,{"Planning",S.meeting},{"Conference",S.meeting},{"Training",S.meeting},{"Board",S.meeting},
        {"Staff room",S.lounge},{"On call",S.lounge}},
}

local function wall(b,x,z,w,d)
    b:solid(x,1.98,z,w,3.96,d)
    b:box(x,0.11,z,w+0.03,0.22,d+0.03,teal)
    b:box(x,2.09,z,w,3.74,d,white)
    b:box(x,0.94,z,w+0.045,0.14,d+0.045,b.color)
end

-- Turn the sliding pocket, fascia and room name together.
local function doorway(b,x,z,length,yaw,name,private)
    local side = math.abs(yaw)==90
    local width = private and 1.52 or 2.12
    local segment = (length-width)/2
    for s=-1,1,2 do
        local u = s*(segment+width)/2
        if side then wall(b,x,z+u,0.18,segment) else wall(b,x+u,z,segment,0.18) end
    end
    b:door(x,z,width,yaw,private and "privacy" or "clinic")
    b:wall(x,3.21,z,side and 0.18 or width,1.5,side and width or 0.18,white)
    b:box(x,2.88,z,3.37,0.58,0.24,b.color,yaw)
    b:sign(name,x+math.sin(math.rad(yaw))*0.13,2.88,z+math.cos(math.rad(yaw))*0.13,0.224,yaw)
end

local function lamp(b,x,z)
    b:box(x,3.89,z,3.26,0.12,0.62,0x455b60)
    b:box(x,3.82,z,3.12,0.028,0.49,0x01fff7e6)
    b:light(x,3.56,z,8.45,0xfff5df,0.89)
end

-- Two extra side entrances let ambulance crews bypass the public corridor.
local function ends(b,plan)
    for i,r in ipairs({{0,10},{10,20},{26,37},{37,48},{0,11},{11,22}}) do
        local x = (r[1]+r[2])/2
        local south = i>4
        local z = south and 40 or 5
        local room = plan[i+2]
        doorway(b,x,south and 35 or 10,r[2]-r[1],south and 180 or 0,room[1])
        if r[2]<48 and r[2]~=20 then wall(b,r[2],z,0.18,10) end
        lamp(b,x,z)
        room[2](b,x,z)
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
    local east = {{"Family",S.lounge},{"Laboratory",C.lab},{"Break room",S.lounge}}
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
            room[2](b,x,z)
        end
    end
end

return function(b)
    local plan = floors[b.floor]
    b.color = plan[2]
    ends(b,plan)
    wings(b)
    for _,x in ipairs({18,22,26,30}) do wall(b,x,18.5,0.18,5) end
    wall(b,24,21,12,0.18)
    for i,name in ipairs({"WC","WC  /  Accessible","Staff WC"}) do
        local x = 16+i*4
        doorway(b,x,16,4,180,name,true)
        S.washroom(b,x)
    end
    b:box(24,2.45,21.13,9.3,1.26,0.15,b.color)
    b:sign(b.floor.."     "..plan[1],24,2.45,21.22,0.38,0)
    S.desk(b,24,25.24)
    for _,x in ipairs({13,24,35}) do
        lamp(b,x,13)
        lamp(b,x,31.25)
        b:box(x,0.004,13,9,0.008,0.12,b.color)
    end
    for _,x in ipairs({11,37}) do
        b:box(x,0.004,22.5,0.12,0.008,18.85,b.color)
        lamp(b,x,21.5)
    end
    lamp(b,24,25.24)
    for _,x in ipairs({27,34,42}) do lamp(b,x,40) end
    if b.floor==0 then S.lobby(b,floors)
    elseif b.floor<=2 then
        -- Keep the inpatient rooms on the storeys supported by the rest interaction.
        wall(b,35,40,0.18,10)
        for i,x in ipairs({28.5,41.5}) do
            doorway(b,x,35,13,180,(b.floor==1 and "Surgical " or "Medical ")..i)
            C.ward(b,x,40)
        end
    else
        for _,x in ipairs({27,41}) do S.lounge(b,x,40) end
        b:prop("krankenhaus_gruenpflanze",34,43.42)
    end
end
