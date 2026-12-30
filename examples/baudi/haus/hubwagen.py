"""Hand pallet truck. Fixed upright tiller, castor, tandem fork rollers and lift cylinder."""


def chassis(m):
    m.solid("deichsel", (0, -.426, .603), (.613, .618, 1.206))
    m.box("honey", (0, -.312, .174), (.625, .315, .212), .028)
    m.box("gold", (0, -.378, .323), (.546, .177, .206), .032)
    m.disc("rubber", (0, -.537, .097), .097, .189, "+x", 32 if not m.lod else 20)
    m.disc("steel", (0, -.537, .097), .053, .221, "+x", 24 if not m.lod else 16)
    if m.lod == 2:
        return
    m.disc("slate", (0, -.537, .229), .093, .232, "+z", 24 if not m.lod else 16)
    m.disc("silver", (0, -.537, .362), .061, .12, "+z", 24 if not m.lod else 16)
    for s in (-1, 1):
        m.box("gold", (.211*s, -.327, .387), (.071, .14, .27), .019, (-17, 0, 0))
        m.box("navy", (.188*s, -.481, .332), (.138, .031, .057))


def forks(m, s):
    x = s*.231
    m.solid(f"gabel_{s}", (x, .358, .065), (.166, 1.046, .13))
    m.slab("gold", (x, .356, .099), (.163, 1.106, .067), .062)
    if m.lod == 2:
        return
    for y in (.672, .793):
        m.disc("rubber", (x, y, .047), .047, .153, "+x", 20 if not m.lod else 12)
        if not m.lod:
            m.disc("silver", (x, y, .047), .022, .171, "+x", 20)
    m.box("honey", (x, .314, .133), (.089, .836, .009))


def hubwagen(m):
    chassis(m)
    for s in (-1, 1):
        forks(m, s)
    m.box("navy", (0, -.663, .72), (.057, .065, .739), .013, (16, 0, 0))
    if m.lod == 2:
        m.box("rubber", (0, -.766, 1.15), (.405, .071, .067))
        return
    m.rail("rubber", [(-.002, -.744, .962), (-.18, -.764, 1.063), (-.18, -.796, 1.147),
                      (-.139, -.812, 1.19), (.139, -.812, 1.19), (.18, -.796, 1.147),
                      (.18, -.764, 1.063), (.002, -.744, .962)], .027, sides=12 if not m.lod else 8)
    m.box("silver", (0, -.768, 1.005), (.079, .044, .178), .012, (16, 0, 0))
    if not m.lod:
        for s in (-1, 1):
            m.disc("graphite", (s*.112, -.537, .097), .029, .011, "+x", 16)
            m.disc("chrome", (s*.119, -.537, .097), .017, .008, "+x", 6)
        for z in (.234, .27, .306):
            m.disc("graphite", (0, -.537, z), .098, .017, sides=24)
        m.box("poppy", (.04, -.77, 1.047), (.154, .029, .042), .008)
        m.disc("graphite", (0, -.576, .395), .061, .194, "+x", 14)
