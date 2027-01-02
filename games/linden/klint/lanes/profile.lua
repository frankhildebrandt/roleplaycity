-- Cross-section of an avenue on the grid, measured from its centreline to the facades.
-- Both streets of a junction use the same distances, so a quadrant is symmetrical.
local Profile = {road=7.5, slab=9.5, wall=11}
local kerb = 1.2

Profile.corner = Profile.road+kerb
Profile.lamp = Profile.road+1
Profile.furniture = Profile.road+0.84
Profile.crossing = Profile.corner+1.5
Profile.past = Profile.corner+3
Profile.stop = Profile.past+0.9
Profile.drain = 16

return Profile
