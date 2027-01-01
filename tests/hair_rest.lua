-- Open hair grows out of the scalp and lies on it. A cut that starts far above the head looks like a hood.
local Hair = require("games.linden.character.hair_catalog")
local curly = {spiral=true,curls=true}

local function scene(path)
    local file = assert(io.open(path,"rb"))
    local a,b,c,d = file:read(20):byte(13,16)
    local text = file:read(a+256*(b+256*(c+256*d)))
    file:close()
    return text
end

-- Return the highest point of every mesh in a library, in millimetres.
local function tops(path)
    local text,high,result = scene(path),{},{}
    for accessor in text:match('"accessors":(%b[])'):gmatch("%b{}") do
        high[#high+1] = tonumber(accessor:match('"max":%[[^,]+,([^,%]]+)')) or false
    end
    for name,position in text:match('"meshes":(%b[])'):gmatch('"name":"([^"]+)","primitives":%[{"attributes":{"POSITION":(%d+)') do
        result[name] = high[position+1]*1000
    end
    return result
end

local count = 0
for _,body in ipairs({"male","female"}) do
    local head = assert(tops("assets/characters/"..body..".glb").skin)
    local libraries = {}
    for _,cut in ipairs(Hair.cuts) do
        local name,pack = cut[4],cut.pack
        if pack and cut[2]>1 and (cut[3]<3 or curly[name]) then
            libraries[pack] = libraries[pack] or tops(("assets/characters/styles-%s-%d.glb"):format(body,pack))
            local rise = libraries[pack][name]-head
            assert(rise>2 and rise<(curly[name] and 20 or 13),("%s %s rises %.1f mm above the head"):format(body,name,rise))
            count = count+1
        end
    end
end
assert(count>40)
print(("Hair at rest · %d open cuts lie on the head"):format(count))
