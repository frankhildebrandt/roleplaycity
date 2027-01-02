local Poses = require("games.linden.character.animation.emote_poses")
local Dances = require("games.linden.character.animation.dances")
local sin, cos, tau = math.sin, math.cos, 2 * math.pi
local min, max = math.min, math.max

local function ease(t, from, to)
    t = min(1, max(0, (t - from) / (to - from)))
    return t * t * (3 - 2 * t)
end

local function pulse(t, a, b, c, d)
    return ease(t, a, b) * (1 - ease(t, c, d))
end

-- The first nod carries the most weight. Each following dip is shallower and returns a little sooner.
local function nod(t)
    return 0.39 * pulse(t, 0.15, 0.39, 0.41, 0.67) + 0.31 * pulse(t, 0.70, 0.91, 0.94, 1.16)
         + 0.24 * pulse(t, 1.20, 1.40, 1.43, 1.66)
end

local function approval(t)
    return pulse(t, 0.24, 0.53, 0.55, 0.78) + 0.81 * pulse(t, 0.72, 0.98, 1.11, 1.56)
end

local function applaud(t)
    local phase = (3.4 * (t - 0.42)) % 1
    return pulse(phase, 0, 0.45, 0.53, 1)
end

-- The order is the wire ID. Each two-second clip has its own lift (span) and return (release), in seconds.
-- Beat drives the two central arm goals. The face, head and trunk follow their own cues in move.
local Emotes = {
    {
        label = "Winken", side = "left", loop = true, span = 0.39, release = 0.47,
        arm = Poses.wave, shape = "open", trail = 0.095,
        beat = function(t) return 0.5 + 0.5 * cos(tau * 1.55 * (t - 0.52)) end,
        move = function(p, t)
            local sway = sin(tau * 1.55 * (t - 0.52))
            p.bow, p.chest = 0.026 + 0.008 * sway, -0.024 + 0.013 * sway
            p.pitch, p.roll = 0.044 - 0.07 * pulse(t, 0.26, 0.53, 0.57, 0.77), 0.061 + 0.019 * sway
            p.smile, p.brow = 0.68 + 0.07 * sway, 0.31 + 0.23 * pulse(t, 0.02, 0.23, 0.33, 0.81)
        end,
    },
    {
        label = "Nicken", span = 0.26, release = 0.37,
        move = function(p, t)
            local dip = nod(t)
            p.pitch, p.roll = 0.054 - dip, 0.028 * pulse(t, 0.7, 1.3, 1.43, 1.83)
            p.bow, p.shrug = 0.10 * nod(t - 0.07), 0.033 * pulse(t, 0, 0.17, 0.19, 0.48) - 0.055 * dip
            p.smile, p.brow, p.squint = 0.14 + 0.23 * ease(t, 0.15, 1.2), 0.23 - 0.35 * dip, 0.19 * dip
        end,
    },
    {
        label = "Kopf schütteln", span = 0.27, release = 0.36,
        move = function(p, t)
            local turn = sin(tau * (t - 0.09) / 0.58) * (1 - ease(t, 1.22, 1.83))
            p.pitch, p.yaw, p.roll = -0.044 + 0.018 * turn, 0.30 * turn, -0.041 * turn
            p.bow, p.chest, p.shrug = -0.014, 0.029 * turn, 0.049 * pulse(t, 0.07, 0.39, 0.56, 1.45)
            p.smile, p.brow, p.squint = -0.13 + 0.04 * turn, -0.07 + 0.15 * turn, 0.12 - 0.06 * turn
        end,
    },
    {
        label = "Daumen hoch", side = "right", span = 0.43, release = 0.45,
        arm = Poses.thumb, shape = "thumb", curl = 0.67, thumb = 0.34, beat = approval,
        move = function(p, t)
            local push = approval(t)
            p.bow, p.chest = 0.024 * push, 0.036 + 0.022 * push
            p.pitch, p.roll = 0.034 - 0.17 * pulse(t, 0.3, 0.56, 0.59, 0.88), 0.104 - 0.025 * push
            p.smile, p.brow = 0.46 + 0.24 * push, 0.23 + 0.19 * approval(t + 0.16)
        end,
    },
    {
        label = "Zeigen", side = "right", span = 0.47, release = 0.47,
        arm = Poses.point, shape = "point", curl = 0.82,
        beat = function(t)
            return pulse(t, 0.24, 0.51, 1.35, 1.70) - 0.32 * pulse(t, 0.66, 0.86, 0.89, 1.10)
        end,
        move = function(p, t)
            local reach = pulse(t, 0.11, 0.49, 1.32, 1.77)
            p.bow, p.chest = 0.033 * reach, 0.14 * reach
            p.pitch, p.yaw = 0.03 - 0.053 * reach, -0.106 + 0.032 * reach
            p.smile, p.brow, p.squint = 0.14 - 0.08 * reach, 0.39 - 0.23 * reach, 0.10 * reach
        end,
    },
    {
        label = "Schulterzucken", side = "both", solo = true, span = 0.43, release = 0.45, delay = 0.04,
        arm = Poses.shrug, shape = "soft",
        beat = function(t) return pulse(t, 0.18, 0.58, 0.96, 1.58) end,
        move = function(p, t)
            local lift = pulse(t, 0.09, 0.46, 0.85, 1.55)
            p.bow, p.chest = -0.023 * lift, 0.031 * lift
            p.pitch, p.roll = 0.064 * lift, 0.17 * pulse(t, 0.15, 0.53, 1.06, 1.67)
            p.smile, p.brow = 0.03 - 0.14 * lift, 0.20 + 0.61 * lift
        end,
    },
    {
        label = "Verbeugen", side = "right", span = 0.41, release = 0.43, still = true,
        arm = Poses.bow, shape = "flat", beat = function(t) return pulse(t, 0.41, 0.86, 1, 1.49) end,
        move = function(p, t)
            local bend = pulse(t, 0.18, 0.79, 0.98, 1.67)
            p.bow = 0.82 * bend - 0.031 * pulse(t, 0, 0.14, 0.15, 0.34)
            p.pitch = -0.23 * pulse(t, 0.08, 0.61, 1.09, 1.71) + 0.035 * ease(t, 1.55, 1.8)
            p.smile, p.brow, p.squint = 0.31 - 0.19 * bend, 0.12 - 0.15 * bend, 0.22 * bend
        end,
    },
    {
        label = "Salutieren", side = "right", span = 0.42, release = 0.46, still = true,
        arm = Poses.salute, shape = "flat", curl = 0.65,
        beat = function(t) return pulse(t, 0.32, 0.55, 0.61, 1.55) end,
        move = function(p, t)
            local lift = pulse(t, 0.03, 0.32, 0.54, 1.52)
            p.bow, p.pitch = -0.022 - 0.024 * lift, 0.037 * lift - 0.021 * pulse(t, 0.72, 0.96, 1, 1.46)
            p.smile, p.brow, p.squint = -0.046 - 0.072 * lift, -0.03 + 0.16 * lift, 0.09 * lift
        end,
    },
    {
        label = "Klatschen", side = "both", loop = true, span = 0.42, release = 0.48,
        arm = Poses.clap, left = Poses.catch, shape = "flat", beat = applaud,
        move = function(p, t)
            local bounce = sin(tau * 1.7 * t)
            p.bow, p.chest = 0.027 + 0.009 * bounce, 0.017 * applaud(t)
            p.pitch, p.roll = -0.032 + 0.035 * bounce, 0.031 + 0.019 * bounce
            p.smile, p.brow = 0.67 + 0.075 * bounce, 0.29 + 0.11 * bounce
        end,
    },
    {
        label = "Hände hoch", side = "both", solo = true, held = 0.75, span = 0.47, release = 0.50, delay = 0.025,
        arm = Poses.high, shape = "open", curl = 0.61,
        beat = function(t) return pulse(t, 0.28, 0.54, 0.57, 0.91) + 0.59 * pulse(t, 0.91, 1.21, 1.29, 1.62) end,
        move = function(p, t)
            local startle = pulse(t, 0, 0.26, 0.43, 1.12)
            p.bow, p.pitch = -0.034 - 0.038 * startle, 0.049 * startle - 0.025
            p.yaw = 0.077 * pulse(t, 0.43, 0.77, 0.84, 1.46)
            p.smile, p.brow = -0.08 - 0.058 * startle, 0.49 + 0.37 * startle
        end,
    },
    {
        label = "Augen abschirmen", side = "right", span = 0.46, release = 0.48, still = true,
        arm = Poses.shade, shape = "flat", curl = 0.78,
        beat = function(t) return pulse(t, 0.52, 0.94, 1.07, 1.49) end,
        move = function(p, t)
            local scan = sin(tau * (t - 0.35) / 2.1) * ease(t, 0.22, 0.69)
            p.bow, p.chest, p.pitch = 0.072 + 0.018 * scan, 0.24 * scan, 0.016 * scan
            p.smile, p.brow, p.squint = 0.025 + 0.032 * scan, -0.03 - 0.055 * scan, 0.41 - 0.16 * scan
        end,
    },
    {
        label = "Herz", side = "both", span = 0.49, release = 0.49,
        arm = Poses.heart, shape = "heart", thumb = 0.12,
        beat = function(t) return pulse(t, 0.46, 0.85, 1.01, 1.58) end,
        move = function(p, t)
            local offer = pulse(t, 0.41, 0.85, 1.19, 1.76)
            p.bow, p.roll = 0.042 * offer, 0.17 * pulse(t, 0.16, 0.68, 1.21, 1.82)
            p.pitch = -0.108 * pulse(t, 0, 0.28, 0.34, 0.69) + 0.042 * offer
            p.smile, p.brow, p.squint = 0.41 + 0.43 * offer, 0.44 - 0.23 * offer, 0.14 * offer
        end,
    },
}

for _, style in ipairs(Dances) do
    for _, dance in ipairs(style) do Emotes[dance.id] = dance end
end
for _, link in ipairs(Dances.links) do Emotes[link.id] = link end

return Emotes
