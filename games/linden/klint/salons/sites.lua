-- Only the pavement arrival is offset. All plans and service zones use the threshold.
local function site(id, name, address, x, z, paint, ink, font, number)
    local service = number and "tattoo" or "salon"
    return {
        id=id, name=name, address=address, service=service, number=number,
        description=(number and "Tattoostudio" or "Friseur").." · "..address,
        origin={x=x, y=0, z=z, yaw=0}, x=x, z=z+2.2, yaw=0,
        paint=paint, ink=ink, font=font, floor=0, half=7, offset=0,
        light=number and 0xfff0d7 or 0xffe3af,
    }
end

local drypoint = site("drypoint", "Drypoint", "31 East Cut Avenue", 274,11869, 0x442939,0xf3b080,"serif",11)
drypoint.floor, drypoint.half, drypoint.offset = 1,6,4
drypoint.floorName = "Keller"
drypoint.description = "Tattoostudio im Keller · "..drypoint.address

local sites = {
    site("slatecuts", "Slate Cuts", "7 Chain Street", -188,11773, 0x15413b,0xf4dfad,"bold"),
    site("brasscomb", "Brass Comb", "15 Pilot Avenue", 533,12253, 0x362620,0xefc67a,"serif"),
    drypoint,
    site("ironmark", "Ironmark", "5 Civic Avenue", -136,11965, 0x20262b,0xff8845,"bold",12),
    site("threadline", "Threadline", "23 Blackwater Boulevard", 1042,12061, 0x30345a,0xd3e9df,"serif",13),
    site("halftone", "Halftone", "33 Civic Avenue", 952,11965, 0x243a5e,0xffb063,"bold"),
}

-- Keep the office, washroom, backwash and stair run outside the editor.
for _,s in ipairs(sites) do
    function s.sales(x,z)
        local depth = -z-s.offset
        return math.abs(x)<s.half-0.1 and depth>0.35 and depth<8.4
            and (s.floor==0 or x> -4.15)
    end
end

return sites
