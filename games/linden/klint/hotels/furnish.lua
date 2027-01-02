local M = require("games.linden.scenery.materials")
local Rooms = require("games.linden.placements.moewenhof.rooms")

local Details = require("games.linden.klint.hotels.details")
local prints = {"regen","fassade","kaskade","werft","nacht","kupfer","pylon","beton"}

-- Positive depth always runs from the corridor towards the window.
return function(b,x,side,w,d,number)
    local s = b.site
    local function printAt(offset)
        return "klint_bild_"..prints[1+(number+offset)%#prints]
    end
    local twin = s.index==1 and number%3==0
    local function place(id,u,v,yaw,lift)
        return b:prop(id,x+side*u,side*(v+2),(yaw or 0)+(side<0 and 180 or 0),lift or 0.012)
    end
    local function part(draw,u,v,yaw,data)
        b:part(draw,x+side*u,0.012,side*(v+2),yaw+(side<0 and 180 or 0),data)
    end
    local function lamp(p,offset,depth,range,tint,power)
        local yaw = math.rad(p.yaw)
        b:light(p.x+depth*math.sin(yaw),p.lift+offset,p.z+depth*math.cos(yaw),range,power,tint)
    end
    local right,left = w/2-0.12,0.12-w/2
    place("motel_dusche",right-0.56,0.7)
    place("motel_wc",right-1.72,0.55)
    place("motel_waschtisch",right-0.27,2.18,-90)
    place("motel_spiegel",right-0.046,2.18,-90,1.56)
    place("motel_handtuchhalter",right-2.27,1.47,90,1.4)
    place("moewenhof_leuchte",right-1.2,1.68,0,3.04)
    b:light(x+side*(right-1.2),2.61,side*3.65,3.15,0.75)
    place("motel_kleiderschrank",left+0.35,2.25,90)
    place("motel_kofferablage",left+0.32,3.57,90)
    place("motel_koffer",left+0.32,3.57,90,0.552)
    local bedZ = d*0.62
    Rooms.bed(place,lamp,right-1.1,twin and bedZ-0.82 or bedZ,-90,twin)
    if twin then Rooms.bed(place,lamp,right-1.1,bedZ+1.12,-90,true) end
    if s.index==3 then
        local face = x+side*(right-0.04)
        b:box(face,1.51,side*(bedZ+2),0.066,3.01,4.27,M.planks+s.wood)
        for dir=-1,1,2 do
            b:box(face-side*0.04,1.51,side*(bedZ+2)+dir*1.95,0.023,3.01,0.049,s.trim)
            place(printAt(dir<0 and 0 or 4),right-0.12,bedZ+dir*0.76,-90,1.27)
        end
    elseif s.index==2 then
        place(printAt(2),right-0.045,bedZ,-90,1.23)
    else
        place("moewenhof_druck",right-0.01,bedZ,-90,1.39)
    end
    part(Details.entry,left+1.02,0.108,0,s.tint)
    if s.index<3 then
        b:box(x+side*(right+0.005),1.55,side*(bedZ+2),0.03,2.9,twin and 4 or 2.9,s.decor.raised)
        part(Details.media,left-0.02,bedZ-0.15,90,s.decor.panel)
        b:solid(x+side*(left+0.2),0.28,side*(bedZ+1.85),0.44,0.56,1.56)
    else
        place(printAt(2),left+0.05,bedZ,90,1.25)
    end
    place("klint_teppich_hotel",right-2.94,bedZ,90)
    place("moewenhof_leuchte",0,bedZ,0,3.04)
    b:light(x,2.65,side*(2+bedZ),6.8,1.09)
    if s.index==1 then
        place("klint_wohn_sessel",left+0.65,d-1.09,143)
        place("klint_wohn_beistelltisch",left+1.71,d-1.08)
        place("motel_becher",left+1.71,d-1.08,0,0.57)
    else
        Rooms.desk(place,lamp,left+1.25,d-2.23)
        place("moewenhof_stehlampe",right-0.5,d-0.86)
        place("klint_wohn_sessel",right-1.42,d-1.3,-135)
        if s.index==3 then
            place("moewenhof_sofa",left+0.52,bedZ,90)
            place("klint_teppich_hafen",left+1.9,bedZ,90)
            place("klint_wohn_beistelltisch",left+1.81,bedZ)
            place("motel_krug",left+1.81,bedZ,0,0.57)
            place("motel_strauss",left+1.81,bedZ,0,0.822)
            place("moewenhof_kommode",left+0.31,5.05,90)
            place("moewenhof_plattenspieler",left+0.31,5.05,90,0.776)
            place("motel_pendelleuchte",0,d-1.75,0,3.04)
        end
        b:light(x,2.33,side*d,4.7,0.76)
    end
end
