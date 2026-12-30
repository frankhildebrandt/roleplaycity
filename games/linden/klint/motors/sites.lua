-- Local origin on the property line facing the street. Negative Z leads into the yard.
local sites = {
    {kind="salvage", name="Cinder Salvage", x=-312,z=12083,turn=180,depth=74,
        paint=0x523832,ink=0xf4a647,light=0xffcf8f,
        lots={"2 Blackwater Boulevard","4 Blackwater Boulevard","1 Ravenmere Drive","3 Ravenmere Drive"}},
    {kind="recovery", name="Hookline Recovery", x=-253,z=12024,turn=-90,
        paint=0x182e47,ink=0xffbf3c,light=0xffdea6,
        lots={"1 Blackwater Boulevard","2 Civic Avenue"}},
    {kind="new", name="Autohaus Lindenholm", x=552,z=12083,turn=180,
        paint=0x173844,ink=0xf2ce86,light=0xffefd5,
        lots={"20 Blackwater Boulevard","22 Blackwater Boulevard"}},
    {kind="used", name="Chain Street Motors", x=168,z=11773,turn=0,
        paint=0x164f50,ink=0xffe09f,light=0xffde9d,
        lots={"11 Chain Street","13 Chain Street"}},
    {kind="tires", name="Grant Tire", x=168,z=12083,turn=180,
        paint=0x293b40,ink=0xe6ac5a,light=0xd1e4f2,
        lots={"10 Blackwater Boulevard","12 Blackwater Boulevard"}},
    {kind="tuner", name="Tiefgang 12", x=936,z=12253,turn=0,
        paint=0x212134,ink=0x52ead2,light=0xafe9ff,
        lots={"23 Pilot Avenue","25 Pilot Avenue","27 Pilot Avenue"}},
}

for i,p in ipairs(sites) do
    p.id,p.depth = 16120000+i*100,p.depth or 37
    p.y,p.yaw = 0,math.rad(p.turn)
    p.c,p.s = math.cos(p.yaw),math.sin(p.yaw)
    p.front,p.office = 24-p.depth,8.5-p.depth
end

function sites.point(p,x,z)
    return p.x+x*p.c+z*p.s,p.z-x*p.s+z*p.c
end

return sites
