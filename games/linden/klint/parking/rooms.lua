local M = require("games.linden.scenery.materials")
local Rooms = {}
local tile,plaster = M.flags+0xbcc6bd,M.plaster+0xe2dac3
local frame,trim = M.iron+0x293d42,M.planks+0x9b6242

-- The glazed office overlooks the street. WC access is independent of the desk.
function Rooms.build(b)
    for _,x in ipairs({-15.8,-11.6,-6.2}) do b:wall(x,1.44,13.3,0.16,2.88,5.08,plaster) end
    b:wall(-13.7,1.44,15.78,4.2,2.88,0.2,plaster)
    b:wall(-8.9,0.55,15.78,5.4,1.10,0.2,trim)
    b:wall(-8.9,1.84,15.78,5.4,1.48,0.056,M.pane+0x91bcc4)
    b:wall(-8.9,2.73,15.78,5.4,0.3,0.2,frame)
    for i=-1,1 do b:box(-8.9+i*1.35,1.84,15.78,0.065,1.5,0.13,frame) end
    for i,x in ipairs({-13.7,-8.9}) do
        local width = i==1 and 4.2 or 5.4
        for s=-1,1,2 do
            b:wall(x+s*(width+1.5)/4,1.44,10.8,(width-1.5)/2,2.88,0.18,plaster)
            b:box(x+s*0.79,1.16,10.8,0.08,2.32,0.25,frame)
        end
        b:wall(x,2.59,10.8,1.5,0.58,0.2,frame)
        b:sign(i==1 and "WC" or "Office",x,2.57,10.686,0.225,180)
        b:box(x,0.009,13.3,width-0.16,0.018,4.8,i==1 and tile or M.planks+0x745a48)
        b:box(x,2.84,13.3,1.83,0.062,0.44,0x18fff2d6)
        b:light(x,2.63,13.3,4.5,0xffe6be,1.1)
    end
    b:wall(-10.56,0.5,15.25,1.57,1,0.65,trim)
    b:box(-10.56,1.02,15.25,1.6,0.054,0.67,frame)
end

function Rooms.install(b,objects,id)
    local p = b.site
    local function prop(name,u,v,yaw,lift)
        local x,z = p.x+u,p.z+v
        objects:place(name,{x=x,z=z,yaw=yaw,lift=p.y+0.018+(lift or 0)-objects.height(x,z)}).fixed = true
    end
    b:door(objects,-13.7,10.8,id)
    b:door(objects,-8.9,10.8,id+1)
    prop("polizei_wc",-14.44,15.12,180)
    prop("polizei_papierhalter",-13.82,15.66,180,0.72)
    prop("krankenhaus_haltegriff",-14.42,15.66,180,1.13)
    prop("polizei_waschbecken",-11.98,12.85,-90)
    prop("polizei_spiegel",-11.72,12.85,-90,1.2)
    prop("kneipe_seifenspender",-11.86,13.126,-90,0.894)
    prop("autohaus_treteimer",-12.31,15.03,0)
    prop("polizei_schreibtisch",-8.28,13.72,90)
    prop("polizei_drehstuhl",-7.23,13.72,-90)
    prop("klint_laptop",-8.28,13.72,90,0.761)
    prop("klint_files",-8.28,14.31,96,0.761)
    prop("polizei_schreibtischlampe",-8.52,12.99,130,0.761)
    prop("polizei_stuhl",-9.5,13.7,90)
    prop("kcpd_radio",-10.56,15.25,180,1.03)
    prop("kcpd_clock",-11.49,13.04,90,1.85)
    prop("krankenhaus_gruenpflanze",-6.96,15.02,0)
end

return Rooms
