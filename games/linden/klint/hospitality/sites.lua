local shops = require("games.linden.klint.houses.shops").list
local sites = {}

-- The threshold can be off centre, or on the rear elevation facing a courtyard. Step is how far the pavement at the door
-- lies above the floor.
local function add(id,address,brand,x,z,yaw,light,step)
    local p = {id=id,address=address,name=brand.name,brand=brand,x=x,y=0,z=z,yaw=yaw,
        c=math.cos(yaw),s=math.sin(yaw),light=light,step=step,hospitality=true}
    p.origin = {x=x,z=z,yaw=math.deg(yaw)}
    p.door = 16140001+#sites
    sites[#sites+1] = p
    sites[address] = p
end

add("pier","Pier Coffee",shops.quay[2],375,11603,math.pi,0xffdbad)
add("lowell","5 East Cut Avenue",
    {name="Lowell Bar",color=0x32322a,ink=0xe6b77c,font="serif"},-244,11869,0,0xff8942)
add("sideb","20 East Cut Avenue",
    {name="Side B",color=0x292039,ink=0xe79772,font="bold"},292,11922,0,0xdd7091)
add("ninth","Ninth St. Diner",shops.estate[2],1018.5,11891,math.pi,0xffe6bb)
add("cutler","13 Crown Street",
    {name="Cutler Coffee",color=0x543829,ink=0xe6ceaa,font="bold"},539,12349,0,0xffefcf)
add("blue","5 Crown Street",
    {name="Blue Hour",color=0x162d4d,ink=0xefc678,font="serif"},335,12349,0,0xffc583)
local yaw = 2.63469395
add("moon","118 Anchor Street",
    {name="Kuttermond",color=0x132d3f,ink=0xfff0c9},54.478+10.5*math.sin(yaw),12800.981+10.5*math.cos(yaw),yaw,0xffb55e,0.154)

function sites.point(p,x,z)
    return p.x+x*p.c+z*p.s,p.z-x*p.s+z*p.c
end

function sites.match(b)
    if not b.store and not b.interior and not b.levels then return sites[b.address or b.shop and b.shop.name] end
end

return sites
