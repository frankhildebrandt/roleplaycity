-- Usage: check3d harness NAME CUT DISTANCE TARGET "body field=value ...;..." [yaws] [sit|cross|walk|run|wave]
local Look = require("games.linden.character.look")
local Studio = require("tests.studio")
local name, cut = arg[3], tonumber(arg[4])
window.open(1800, 1300, "Harness", true)
window.limit(0)
local renderer = Renderer.new(1024, require("engine.client.shader"))
local spec, yaws = {}, {}
for v in (arg[8] or "0.4 3.5"):gmatch("[%d%.%-]+") do yaws[#yaws + 1] = tonumber(v) end
for row in arg[7]:gmatch("[^;]+") do
    for _, yaw in ipairs(yaws) do spec[#spec + 1] = {row, yaw} end
end
local columns = math.min(#spec, tonumber(os.getenv("COLUMNS") or 4))
Studio.sheet(renderer, name, columns, math.ceil(#spec / columns), function(p, i)
    local row, yaw = unpack(spec[i] or spec[1])
    local look = Look.neutral()
    look.body, look.outfit, look.harness, look.harnessColor, look.harnessMetal = tonumber(row:match("%d+")), 8, cut, 1, 2
    look.briefs, look.briefsColor = 5, 9
    for key, value in row:gmatch("(%a+)=(%d+)") do look[key] = tonumber(value) end
    p.yaw, p.id = yaw, 1
    p.state.look, p.state.sitting = Look.encode(look), arg[9] == "sit" or arg[9] == "cross"
    p.state.legPose = arg[9] == "cross" and 3 or 2
    local speed = ({walk = 1.55, run = 7.6})[arg[9]]
    if speed then p.speed, p.lead = speed, 84 end
    p.state.wave = arg[9] == "wave" and 1 or 0
    return tonumber(arg[5]), tonumber(arg[6]), 11
end)
print("PASS")
