local read = require("games.linden.controls")
local camera = require("engine.client.camera").new()
local saved, focused = input, window.focused
local down, actions = {}, {}
local function held(code) return down[code] == true end
input = {down=held, pressed=held, delta=function() return 0,0 end, mouse=function() return false end,
    wheel=function() return 0 end}
window.focused = function() return true end
local function dispatch(action) actions[#actions+1] = action end
local function intent(up, dive, fast, wantFast, wantVertical)
    down = {[key.shift]=fast, [key.ctrl]=dive, [key.space]=up, [string.byte("V")]=true, [string.byte("W")]=true}
    local x,z,run,talk,control = read(camera, 1/60, dispatch, {state={depth=0}})
    assert(x == 0 and z == -1 and talk and run == wantFast and control == wantVertical and #actions == 0)
end
intent(false,false,false,false,false)
intent(false,false,true,true,false)
intent(false,true,true,false,true)
intent(true,false,false,true,true)
intent(true,true,true,true,true)
read(camera, 1/60, dispatch, {state={}})
assert(actions[1] == "jump")
input, window.focused = saved, focused
