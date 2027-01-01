-- Every chair of Tidebound as {u, v, turn in degrees, aisle}. Rows bend around the couple, the long table around the dance floor.
local Site = require("games.linden.klint.tides.site")
local Seats = {rows={},table={}}
local rows = {{4.9,4,16,56},{6.3,5,13,55},{7.7,5,10.5,43},{9.1,4,9,29}}

for _,row in ipairs(rows) do
    local r,count,from,to = unpack(row)
    for side=-1,1,2 do
        for i=0,count-1 do
            local a = side*(from+(to-from)*i/(count-1))
            local rad = math.rad(a)
            Seats.rows[#Seats.rows+1] = {r*math.sin(rad),Site.stage.v-r*math.cos(rad),-a,i==0 and side}
        end
    end
end

-- Keep this in step with seat() in examples/gezeiten/feast.py, which lays the plates.
local half = 58.5
local function places(r,count,outside)
    for i=0,count-1 do
        local a = -half+2*half*i/(count-1)
        local rad = math.rad(a)
        Seats.table[#Seats.table+1] = {-r*math.cos(rad),Site.feast.v-r*math.sin(rad),outside and 90-a or -90-a}
    end
end
places(6.98,18,true)
places(5.66,14,false)

return Seats
