-- Apertures share a common wall anchor so a campaign can change without moving the frame.
local function campaigns(site)
    for i,campaign in ipairs({"signal","pier","sterling"}) do
        site:place("ironhook_"..campaign,{x=70+i*2.35,z=17.296,lift=1.16})
    end
    site:place("ironhook_harbor",{x=76.13,z=37.5,yaw=90,lift=3.88,scale=0.86})
    site:place("ironhook_harbor",{x=77,z=16.704,yaw=180,lift=1.15})
    site:place("ironhook_pier",{x=65.68,z=34.79,yaw=180,lift=1.32})
    site:place("ironhook_signal",{x=88.3,lift=1.12,z=47.703,yaw=180})
    site:place("ironhook_sterling",{x=80.07,lift=1.12,z=47.703,yaw=180})
end

local function concourse(site)
    for _,pad in ipairs(require("games.linden.klint.airport.terminal").pads) do
        site:place("ironhook_seat_blue",pad)
    end
    for _, machine in ipairs(require("games.linden.klint.airport.vending")) do
        site:place("ironhook_cigarettes", machine.cabinet)
    end
    site:row("ironhook_phone",{x=81.06,z=17.29,count=2,dx=0.82,lift=0.86})
    site:row("ironhook_phone",{x=68.43,z=9.79,count=2,dx=0.82,lift=0.86,yaw=180})
    site:place("ironhook_news",{x=70.37,z=9.52,yaw=180,lift=0.03})
    site:place("ironhook_news",{x=86.6,z=16.32,yaw=178,lift=0.03})
    site:place("ironhook_news",{x=95.46,z=-1.24,yaw=180,lift=0.043})
    site:place("motel_krug",{x=86.46,z=11.78,lift=1.085})
    site:place("motel_strauss",{x=86.46,z=11.78,lift=1.337})
    site:place("motel_glocke",{x=88.46,z=11.36,lift=1.085})
    site:place("polizei_akten",{x=89.75,z=11.85,lift=1.085,yaw=9})
    for _,p in ipairs({{77,6},{77,11},{89.3,6},{87,18.96},{65.7,33.29}}) do
        site:place("ironhook_terrazzo",{x=p[1],z=p[2],lift=0.025})
    end
    for _,p in ipairs({{54.4,8.5},{72.89,6.21},{90.73,15.77},{74.1,17.92},
                      {89.94,18.21},{80.08,47.02},{89.79,46.94},{98.99,23.91}}) do
        site:place("ironhook_bin",{x=p[1],z=p[2],lift=0.028})
    end
    for _,p in ipairs({{65.31,9.43},{72.96,15.96},{91.02,7.44},{62.98,33.98},
                      {75.17,17.98},{78.44,47.02},{89.72,29.06},{93.11,18.07}}) do
        site:place("krankenhaus_gruenpflanze",{x=p[1],z=p[2],lift=0.03})
    end
    site:place("krankenhaus_wasserspender",{x=83.44,z=17.58,lift=0.03})
    site:place("ironhook_directory",{x=91.73,z=11.73,yaw=-90,lift=1.25,scale=1.12})
    for _,x in ipairs({55.97,65}) do
        site:place("restaurant_serviette",{x=x-0.09,z=5.43,lift=0.83,yaw=22})
        site:place("motel_becher",{x=x-0.277,z=5.91,lift=0.83,yaw=152})
    end
    site:place("polizei_wanduhr",{x=87,z=17.15,lift=2.41,scale=1.5})
end

local function interview(site)
    for _,z in ipairs({21.5,30.5}) do
        site:place("polizei_wanduhr",{x=56.8,z=z-1.6,yaw=-90,lift=2.44})
        site:place("ironhook_directory",{x=56.8,z=z+1.76,yaw=-90,lift=1.24,scale=0.64})
        site:place("polizei_akten",{x=51.27,z=z-0.65,lift=1.085,yaw=-12})
        site:place("motel_becher",{x=52.61,z=z-1.04,lift=1.085,yaw=136})
        site:place("krankenhaus_gruenpflanze",{x=49.14,z=z-3.49,lift=0.03})
        site:place("ironhook_terrazzo",{x=52.5,z=z-1.19,lift=0.025})
    end
    site:place("ironhook_directory",{x=51.86,z=35.2,lift=1.19,scale=1.05})
    site:place("ironhook_harbor",{x=64.92,z=35.2,lift=1.49,scale=0.67})
    site:place("polizei_wanduhr",{x=57.14,z=35.2,lift=2.34})
    site:place("krankenhaus_wasserspender",{x=48.58,z=38.33,yaw=90,lift=0.03})
    site:place("polizei_kaffeeautomat",{x=58.18,z=47.45,lift=1.173,yaw=180})
    site:row("motel_becher",{x=58.74,z=47.3,lift=1.173,dx=0.214,count=3})
    site:place("krankenhaus_gruenpflanze",{x=60.69,z=47.02,lift=0.03})
    for _,x in ipairs({54,64.41}) do
        site:place("polizei_akten",{x=x-1.42,z=38.33,lift=1.085,yaw=13})
        site:place("polizei_formular",{x=x+0.08,z=38.42,lift=1.085,yaw=-7})
        site:place("motel_becher",{x=x+0.24,z=37.91,lift=1.085})
        site:place("ironhook_terrazzo",{x=x,z=37.87,lift=0.025})
    end
    site:place("polizei_becher",{x=65.67,z=20.33,lift=0.789})
end

local function police(site)
    site:row("polizei_ordner",{x=105.31,z=13.29,yaw=-90,count=7,dz=0.093,lift=1.173})
    site:place("polizei_kaffeeautomat",{x=105.29,z=12.52,yaw=-90,lift=1.173})
    site:place("ironhook_harbor",{x=105.64,z=13.13,yaw=-90,lift=1.93,scale=0.44})
    site:place("polizei_akten",{x=98.88,z=12.86,lift=1.085,yaw=-17})
    site:place("polizei_becher",{x=100.11,z=12.61,lift=1.085})
    site:place("polizei_funkgeraet",{x=91.32,z=25.46,lift=1.14,yaw=80})
    site:place("ironhook_directory",{x=94.4,z=17.15,lift=1.35,scale=0.7})
end

return function(site)
    site:place("ironhook_gate_frame",{x=84,z=48})
    for _,x in ipairs({78.61,89.39}) do site:place("ironhook_guard_steel",{x=x,z=52.26}) end
    campaigns(site)
    concourse(site)
    interview(site)
    police(site)
end
