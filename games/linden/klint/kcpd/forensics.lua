local navy, steel, enamel = 0x203646,0x535f64,0xd3dad6

-- A continuous worktop with removable instruments and a strip of cold task lighting.
local function bench(b,x,z)
    b:wall(x,0.46,z,5.6,0.92,1.22,0x759795)
    b:box(x,0.955,z,5.78,0.07,1.29,enamel)
    b:box(x,0.082,z,5.61,0.164,1.226,steel)
    for i=-3,3 do
        for side=-1,1,2 do
            b:box(x+i*0.8,0.53,z+side*0.616,0.774,0.695,0.025,0x98b7b2)
            b:box(x+i*0.8,0.76,z+side*0.645,0.275,0.035,0.043,steel)
        end
    end
    for side=-1,1,2 do b:post(x+side*2,2.95,z,0.032,1.30,steel) end
    b:box(x,2.95,z,4.62,0.12,0.32,steel)
    b:box(x,2.88,z,4.49,0.04,0.25,0x01e3faff)
    b:prop("krankenhaus_schale",x+0.07,z+0.23,0,0.99)
    b:prop("krankenhaus_klemmbrett",x-1.08,z+0.22,-8,0.99)
    b:prop("krankenhaus_hocker",x-1.15,z+1.23,180)
    b:prop("krankenhaus_rollwagen",x+3.84,z,90)
end

local function microscope(b,x,z)
    b:box(x,1.022,z,0.35,0.064,0.44,navy)
    b:box(x,1.25,z-0.134,0.12,0.4,0.09,enamel)
    b:box(x,1.191,z,0.245,0.032,0.244,steel)
    b:box(x,1.423,z-0.033,0.145,0.112,0.285,enamel)
    b:post(x,1.252,z+0.061,0.074,0.13,navy)
    for side=-1,1,2 do b:post(x+side*0.048,1.473,z+0.058,0.054,0.126,navy) end
end

local function laboratory(b)
    for _,z in ipairs({9.35,16.75}) do
        bench(b,-9.6,z)
        microscope(b,-11.75,z+0.1)
        b:prop("krankenhaus_bildschirm",-7.8,z-0.23,0,0.99)
        b:prop("krankenhaus_tastatur",-7.8,z+0.18,0,0.99)
    end
    for i=0,3 do b:prop("krankenhaus_schrank",-12.8+i*1.25,21.56,180) end
    b:prop("krankenhaus_waschplatz",-7.45,21.56,180)
    b:prop("krankenhaus_spender",-6.38,21.91,180,1.42)
    b:prop("krankenhaus_untersuchungslicht",-12.86,6.12,90)
    b:prop("krankenhaus_gruenpflanze",-6,5.5,0)
end

local M = require("games.linden.scenery.materials")
local teal, cold = 0x285866, 0x01d7fbff

-- A copy stand and two angled work lights frame the evidence photography station.
local function photography(b)
    local x,z = -9.55,28.5
    b:wall(x,0.43,z,3.8,0.86,1.56,navy)
    b:box(x,0.91,z,3.91,0.1,1.66,enamel)
    b:box(x,0.969,z,2.38,0.016,1.42,teal)
    b:box(x,1.76,z-0.72,0.094,1.6,0.094,steel)
    b:box(x,2.49,z-0.36,0.096,0.095,0.83,steel)
    b:box(x,2.37,z,0.38,0.19,0.23,0x151f26)
    b:post(x,2.1,z,0.186,0.18,navy,nil,18)
    b:post(x,2.08,z,0.159,0.02,0x15193547,nil,18)
    for s=-1,1,2 do
        b:box(x+s*1.52,1.39,z,0.056,0.91,0.06,steel)
        b:box(x+s*1.39,1.76,z,0.24,0.12,1,navy)
        b:box(x+s*1.31,1.69,z,0.31,0.025,0.94,cold)
        b:prop("kcpd_report",x+s*1.53,z+0.46,s*11,0.97)
        for i=0,14 do b:box(x+s*0.99,0.98,z-0.54+i*0.078,0.068,0.005,0.077,i%2==0 and enamel or 0x101c22) end
    end
    b:prop("kcpd_radio",x-0.28,z+0.12,115,0.98)
    b:prop("polizei_transportkoffer",x+0.47,z,16,0.98)
    b:light(x,2.02,z,2.6,0xe6fcff,1.12)
end

local function cabinet(b)
    local x,z = -13.11,28.5
    b:wall(x,0.475,z,1.12,0.95,3.92,steel)
    b:box(x,1.63,z,1.11,1.36,3.86,M.pane+0xb0cfd2)
    b:box(x,1.63,z-1.94,1.11,1.36,0.08,enamel)
    b:box(x,1.63,z+1.94,1.11,1.36,0.08,enamel)
    b:box(x,2.47,z,1.26,0.36,4,teal)
    b:box(x,2.27,z,1.12,0.04,3.86,cold)
    for j=-1,1 do
        b:box(x,1.42+j*0.455,z,1.12,0.033,3.82,enamel)
        for i=-4,4 do
            local h = 1.44+j*0.455
            b:box(x+0.16,h+0.137,z+i*0.41,0.52,0.27,0.36,0xa2bec2)
            b:box(x+0.16,h+0.282,z+i*0.41,0.53,0.04,0.372,(i+j)%3==0 and 0xcf963e or teal)
            b:box(x+0.426,h+0.146,z+i*0.41,0.02,0.111,0.21,0xf5ebd7)
        end
    end
    b:light(x+0.38,2.18,z,3.4,0xc0efff,0.86)
end

return function(b)
    laboratory(b)
    photography(b)
    cabinet(b)
    b:prop("kcpd_board",-9.9,22.09,0,0.96)
    b:prop("krankenhaus_rollwagen",-7.43,24.3,90)
    b:prop("polizei_schreibtisch",-9.8,34.41,180)
    b:prop("polizei_drehstuhl",-9.8,33.36,0)
    b:prop("kcpd_laptop",-9.8,34.41,180,0.77)
    b:prop("kcpd_files",-10.41,34.41,175,0.77)
    b:prop("kcpd_clock",-6.53,34.91,180,2.1)
    for _,z in ipairs({9.35,16.75}) do
        b:light(-9.6,2.72,z,5.1,0xe2fbff,0.92)
        b:box(-10.27,1.07,z-0.29,1.09,0.15,0.35,teal)
        for i=-4,4 do
            local x = -10.27+0.114*i
            b:post(x,1.13,z-0.29,0.076,0.192,0xc6e5e9,nil,10)
            b:post(x,1.31,z-0.29,0.087,0.061,i<0 and 0xad4f41 or navy,nil,10)
        end
    end
    b:box(-4.37,1.57,8.27,0.072,0.56,4.2,teal)
    b:sign("FORENSIC SCIENCES",-4.317,1.57,8.27,0.25,90,0xeaffff)
    b:box(-4.38,1.23,8.27,0.077,0.045,4.2,0xd3a362)
end
