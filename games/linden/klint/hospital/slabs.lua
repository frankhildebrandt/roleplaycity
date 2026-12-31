local Site = require("games.linden.klint.hospital.site")
local slabs,openings = {},{}
for _,axis in ipairs(Site.cores) do
    for _,v in ipairs({Site.x+axis-Site.width,Site.z+Site.start,Site.x+axis+Site.width,Site.z+Site.back}) do
        openings[#openings+1] = v
    end
end

-- The same slabs as in Stairs.slab, and the roof of the shell without any stairs.
for n=1,Site.top+1 do
    local top,roof = Site.base(n),n>Site.top
    slabs[n] = {top-0.24,roof and top+0.28 or top,Site.x,Site.z,Site.x+48,Site.z+45,roof and {} or openings}
end

return slabs
