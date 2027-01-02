-- What a cloud behind a vehicle is made of. Lengths are radii in metres, life is in seconds, rise in metres per second.
-- The fields go straight to renderer:puff, see native/graphics/puffs.hpp.
return {
    spray = {color = 0xdfe5e8, cover = 0.62, life = 1.3, size = 0.22, growth = 1.05, rise = -0.10, grit = 0.7, puddle = 1},
    sand = {color = 0xdcc9a4, cover = 0.74, life = 2.6, size = 0.22, growth = 1.35, rise = 0.16, grit = 0.35},
    earth = {color = 0xa89274, cover = 0.74, life = 3.0, size = 0.22, growth = 1.50, rise = 0.18, grit = 0.2},
    gravel = {color = 0xc0b8ab, cover = 0.62, life = 2.6, size = 0.20, growth = 1.35, rise = 0.16, grit = 0.3},
    snow = {color = 0xf1f5fa, cover = 0.60, life = 2.2, size = 0.20, growth = 1.30, rise = 0.05, grit = 0.5},
    smoke = {color = 0xe9ebec, cover = 0.46, life = 2.4, size = 0.24, growth = 1.70, rise = 0.32, grit = 0.05},
    breath = {color = 0xf1f5f8, cover = 0.42, life = 1.5, size = 0.045, growth = 0.17, rise = 0.12},
    tobacco = {color = 0xe9ecee, cover = 0.50, life = 2.4, size = 0.035, growth = 0.13, rise = 0.10},
    petrol = {color = 0xe6e9ec, cover = 0.17, life = 2.0, size = 0.05, growth = 0.62, rise = 0.26},
    diesel = {color = 0xb9bbbd, cover = 0.20, life = 2.2, size = 0.06, growth = 0.70, rise = 0.28},
}
