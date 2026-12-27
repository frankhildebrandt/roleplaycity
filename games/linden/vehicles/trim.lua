local rubber, bright, lens = 0x202c30, 0xd9d8c8, 0xdde8e7
local indicator, tail = 0xef942d, 0xc33829

local function bumper(g, endSign, near)
    local s = endSign
    g:box(0, 0.343, s*1.927, 1.733, 0.154, 0.148, rubber)
    g:box(0, 0.396, s*1.996, 1.633, 0.024, 0.022, bright)
    g:box(0, 0.356, s*2.013, 0.491, 0.117, 0.019, 0xe9e5d6)
    if not near then return end
    g:box(-s*0.215, 0.356, s*2.024, 0.046, 0.113, 0.012, 0x2f6477)
end

local function lamps(g, s, near)
    local x = s*0.612
    local n = near and 14 or 8
    g:tube(x,0.636,-1.929, x,0.636,-1.965, 0.161,0.149,n,bright)
    g:tube(x,0.636,-1.966, x,0.636,-1.986, 0.125,0.112,n,lens)
    g:box(s*0.79, 0.49, -1.947, 0.132, 0.069, 0.044, indicator)
    g:box(s*0.671, 0.662, 1.942, 0.262, 0.235, 0.059, rubber)
    g:box(s*0.671, 0.702, 1.978, 0.223, 0.115, 0.026, tail)
    g:box(s*0.729, 0.606, 1.978, 0.108, 0.057, 0.026, indicator)
    g:box(s*0.614, 0.606, 1.978, 0.103, 0.057, 0.026, 0xdfdad0)
    if not near then return end
    g:tube(x,0.636,-1.986, x,0.636,-1.992, 0.078,0.066,n,0xa4b9ba)
end

local function flank(g, s, paint, roof)
    g:box(s*0.896, 0.775, 0.036, 0.022, 0.025, 3.43, roof)
    g:box(s*0.891, 0.495, 0.197, 0.009, 0.509, 0.013, rubber)
    g:box(s*0.891, 0.299, 0, 0.016, 0.033, 1.647, rubber)
    for _, z in ipairs({0.024, 0.635}) do
        g:box(s*0.897, 0.707, z, 0.025, 0.053, 0.184, rubber)
        g:box(s*0.912, 0.716, z, 0.021, 0.029, 0.141, bright)
    end
    g:tube(s*0.80,0.961,-0.721, s*0.91,1.036,-0.72, 0.027,0.024,6,rubber)
    g:box(s*0.946, 1.047, -0.721, 0.155, 0.115, 0.094, paint, -s*0.23)
    g:box(s*0.934, 1.047, -0.673, 0.131, 0.09, 0.013, 0x95afb2, -s*0.23)
    g:tube(s*0.253,0.946,-0.945, s*0.376,0.992,-0.913, 0.013,0.013,5,rubber)
    g:box(s*0.344, 0.995, -0.914, 0.56, 0.018, 0.015, rubber, 0, 0, s*0.028)
end

-- A split intake, circular lamps and a contrasting roof identify the island hatchback.
return function(g, paint, roof, near)
    g:box(0, 0.589, -1.943, 0.886, 0.252, 0.039, rubber)
    g:box(0, 0.69, 1.942, 0.562, 0.038, 0.031, bright)
    for side = -1, 1, 2 do
        bumper(g, side, near)
        lamps(g, side, near)
        if near then flank(g, side, paint, roof) end
    end
    if not near then return end
    for i = 0, 3 do
        g:box(0, 0.509+i*0.054, -1.966, 0.822, 0.019, 0.019, 0x7d9192)
    end
    g:box(0, 0.59, -1.979, 0.081, 0.255, 0.018, paint)
    g:box(0, 0.592, -1.993, 0.048, 0.103, 0.014, roof, 0, 0, 0.4)
    g:box(0, 1.479, 1.413, 0.395, 0.041, 0.028, tail)
    g:box(0, 1.433, -0.445, 0.251, 0.083, 0.043, rubber)
    g:box(0, 1.433, -0.42, 0.226, 0.062, 0.011, 0x859fa4)
    g:box(0, 1.488, -0.46, 0.024, 0.104, 0.023, rubber)
end
