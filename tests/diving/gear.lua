local Avatar = require("games.linden.avatar")
local Gear = require("games.linden.diving.gear")
local Game = require("games.linden")
local Ink = require("games.linden.tattoos.codec")
local Look = require("games.linden.character.look")

-- Put on the mask over several existing accessories. A changing gauge must never reset the rig or ink.
for body = 1, 2 do
    local player, avatar, look = Game.spawn(1,"Mira"), Avatar.new(), Look.neutral()
    look.body, look.glasses, look.hat, look.headwear, look.eyewear, look.mask = body, 2, 2, 3, 4, 2
    local code = Look.encode(look)
    local ink = Ink.encode({[6] = {motif=5, dye=3, size=6, angle=2, x=9, y=8}})
    local state = player.state
    state.look, player.ink = code, ink
    avatar:animate(player, 1)
    assert(avatar.look.headwear == 3 and avatar.look.eyewear == 4 and not avatar.gear)
    state.tank = 1
    avatar:animate(player, 2)
    assert(Gear.worn(state) and avatar.gear and avatar.look.glasses == 1 and avatar.look.hat == 1)
    assert(avatar.look.eyewear == 1 and avatar.look.headwear == 1 and avatar.look.mask == 1)
    local pose, parts = avatar.pose, avatar.parts
    for i = 1, 100 do
        state.tank = (100-i)/100
        avatar:animate(player, 2+i/60)
        assert(avatar.pose == pose and avatar.parts == parts and avatar.ink == ink and state.look == code)
    end
    assert(Gear.worn(state))
    for _, key in ipairs({"car", "sitting", "bed", "climb", "ragdoll"}) do
        state[key] = true
        assert(not Gear.worn(state))
        state[key] = nil
    end
    state.tank = nil
    avatar:animate(player, 4)
    assert(not avatar.gear and avatar.ink == ink and Look.encode(avatar.look) == code)
end
