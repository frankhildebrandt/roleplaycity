-- Append only. The position of an entry is sent over the network, its id names the article in the bag.
--
-- "strike" lists the length of an attack, the moment it lands and the pause before the next one in seconds. "reach" is
-- the gap a melee weapon bridges between two people, "range" the distance of a shot, both in metres. "pace" limits
-- the walking speed while the weapon is raised. "wound" is what an examination finds afterwards.
local Weapons = {
    {id = "knife", wound = "stab", damage = 35, strike = {0.62, 0.26, 0.10}, reach = 1.35, pace = 3.25},
    {id = "bat", wound = "blow", damage = 30, strike = {0.95, 0.38, 0.15}, reach = 1.80, pace = 3.25},
    {id = "crowbar", wound = "blow", damage = 35, strike = {1.05, 0.46, 0.20}, reach = 1.65, pace = 3.25},
    {id = "pistol", wound = "shot", damage = 50, strike = {0.32, 0, 0.18}, range = 60, pace = 1.55},
}

for index, weapon in ipairs(Weapons) do
    weapon.index = index
    Weapons[weapon.id] = weapon
end

return Weapons
