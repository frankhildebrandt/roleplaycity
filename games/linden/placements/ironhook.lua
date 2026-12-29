local Furniture = require("games.linden.placements.polizei.moebel")

local function office(site)
    Furniture.desk(site,108.5,2.95,180,true)
    Furniture.archive(site,106.24,4.96,90)
    Furniture.plant(site,111.99,0.93)
    site:place("polizei_revierkarte",{x=112.66,z=3.12,yaw=-90,lift=1.27})
    site:place("polizei_wanduhr",{x=107.65,z=6.36,yaw=180,lift=1.86})
    site:place("polizei_pinnwand",{x=105.94,z=2.1,yaw=90,lift=1.39})
end

local function changing(site)
    site:row("polizei_schliessfach",{x=113.75,z=0.62,count=9,dx=0.59})
    Furniture.lockers(site,119.44,5.46,7)
    site:row("polizei_umkleidebank",{x=116.23,z=3.02,count=2,dx=2.14,yaw=180})
    site:place("polizei_spiegel",{x=112.95,z=2.61,yaw=90,lift=1.07,scale=1.45})
    site:place("polizei_wanduhr",{x=117.22,z=6.36,yaw=180,lift=1.99})
end

local function armory(site)
    site:row("polizei_waffenschrank",{x=119.38,z=11.46,count=5,dz=1.04,yaw=-90})
    site:row("polizei_waffenschrank",{x=114,z=16.29,count=4,dx=1.04,yaw=180})
    site:place("polizei_schalter",{x=116.84,z=13.41,yaw=-90})
    site:place("polizei_transportkoffer",{x=116.89,z=13.72,yaw=-83,lift=1.04})
    site:place("polizei_formular",{x=116.76,z=12.78,yaw=-97,lift=1.04})
    site:place("polizei_pinnwand",{x=117.4,z=10.65,lift=1.37})
end

local function interrogation(site)
    Furniture.meeting(site,110.18,13.74,2)
    site:place("polizei_aufnahmegeraet",{x=110.18,z=13.74,lift=0.761})
    site:place("polizei_wanduhr",{x=110.21,z=10.65,lift=1.93})
    site:place("polizei_spiegel",{x=112.65,z=13.74,yaw=-90,lift=1.27,scale=1.52})
end

local function holding(site)
    local intake=site.world:group({x=104.69,z=13082.29,yaw=90})
    Furniture.counter(intake,0,0,true)
    intake:row("polizei_drehstuhl",{x=-0.94,z=-1.05,count=2,dx=1.99})
    Furniture.archive(site,100.63,25.36,90)
    site:place("polizei_pinnwand",{x=100.17,z=27.91,yaw=90,lift=1.41})
    site:row("polizei_schliessfach",{x=100.59,z=31.64,count=10,dz=0.59,yaw=90})
    site:row("polizei_wartebank",{x=101.08,z=39.9,count=3,dz=2.15,yaw=90})
    site:place("polizei_wanduhr",{x=100.16,z=41.25,yaw=90,lift=1.9})
    Furniture.desk(site,104,34.34,-90)
    site:place("polizei_lagebild",{x=104.6,z=47.74,lift=1.26,yaw=180})
    for i=0,4 do
        local z=20+i*6
        site:place("polizei_sichtschutz",{x=118.11,z=z+1.85,yaw=90})
        site:place("polizei_papierhalter",{x=119.78,z=z+1.72,yaw=-90,lift=0.74})
        site:place("polizei_umkleidebank",{x=114.29,z=z+2.42,yaw=180})
    end
end

return function(objects)
    objects:place("ironhook_twin",{x=103,z=13140,yaw=-117})
    local site=objects:group({x=0,z=13056})
    require("games.linden.placements.ironhook_hall")(site)
    office(site)
    changing(site)
    armory(site)
    interrogation(site)
    holding(site)
    site:place("polizei_drehstuhl",{x=92.25,z=23.47,yaw=-90})
    site:place("polizei_drehstuhl",{x=66.4,z=19.51})
    site:place("polizei_notebook",{x=66.39,z=20.58,lift=0.789,yaw=180})
    site:place("polizei_schreibtischlampe",{x=65.22,z=20.89,lift=0.789,yaw=134})
    site:place("polizei_formular",{x=65.72,z=20.67,lift=0.789,yaw=172})
    site:place("polizei_funkgeraet",{x=67.83,z=19.97,lift=0.789,yaw=-94})
    site:place("polizei_akten",{x=67.85,z=19.16,lift=0.789,yaw=-88})
end
