local Signal = {}

-- A deterministic, non-musical broadband test signal. No physical input is opened.
function Signal.frame(seed)
    local bytes = {}
    for i = 1, opus.samples do
        seed = (seed * 16807) % 2147483647
        local value = math.floor((seed / 2147483647 - 0.5) * 20000) % 65536
        bytes[i] = string.char(value % 256, math.floor(value / 256))
    end
    return table.concat(bytes)
end

function Signal.energy(pcm, channel)
    local width, sum = channel and 4 or 2, 0
    for i = channel == 2 and 3 or 1, #pcm, width do
        local lo, hi = pcm:byte(i, i + 1)
        local sample = (lo + hi * 256 + 32768) % 65536 - 32768
        sum = sum + sample^2
    end
    return math.sqrt(sum / (#pcm / width))
end

return Signal
