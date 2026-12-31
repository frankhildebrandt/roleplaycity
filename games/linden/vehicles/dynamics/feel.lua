-- The whole gap between a measured car and the game lives here. A value of 1 leaves the measured figure alone.
return {
    thrust = 1.25,              -- engine torque at the wheels
    grip = 1.18,                -- tyre friction on a dry road
    brake = 1.5,                -- force of the brakes
    bite = 1.6,                 -- how much harder a tyre holds against the brakes than against the engine or a bend
    governor = 280 / 3.6,       -- m/s at which every vehicle stops pulling, unless the server team released it
    wire = 103,                 -- m/s that nobody passes, because the packets end at 105
    reverse = 12,               -- m/s in reverse gear
    counter = 0.62,             -- share of a slide the front wheels correct on their own
    stability = 3.4,            -- how firmly the car follows the wheel, per second. The handbrake switches it off.
    assist = 0.85,              -- share of the side grip that the traction control protects from the throttle
    drift = 0.55,               -- radians a car may slide sideways before it catches itself
    catch = 4.5,                -- how firmly it does so, per second
    slide = 0.34,               -- side grip left on a locked axle
    bounce = 0.14,              -- share of the impact speed a body springs back with
    scrape = 0.24,              -- friction along a wall or another car
    scratch = 0.42,             -- friction of bodywork on the road
    undercut = 0.4,             -- how far below the centre of mass a blow lands, as a share of its height
    toss = 0.08,                -- share of a blow that lifts the car
    rollover = 11,              -- how much more a fall crumples the body than the same energy against a wall
    durability = 26,            -- m/s into a solid wall that leaves a car body beyond driving
}
