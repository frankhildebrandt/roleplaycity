local Site = {
    x=633,z=11814, pitch=4.2, top=5,
    cores={14,34}, start=16, turn=21, back=23.5, width=2, steps=14,
    lift={x=34,z=25.6}, lock={stairs=13.6,lift=30.6,half=1.62},
}

function Site.lot(x,z)
    return (x==624 or x==672) and (z==11808 or z==11856)
end

local plots = {
    ["28 Chain Street"]=629, ["30 Chain Street"]=667,
    ["39 East Cut Avenue"]=629, ["41 East Cut Avenue"]=667,
}

function Site.replace(b)
    return plots[b.address]==b.x and b.z>11795 and b.z<11869
end

function Site.base(level)
    return 0.03+level*Site.pitch
end

function Site.inside(x,z)
    return x>=633 and x<=681 and z>=11814 and z<=11859
end

-- The two flights share the lower floor ID until the last tread on the return side.
function Site.rise(dx,z)
    local step = math.min(Site.steps,math.floor((z-Site.start)*Site.steps/(Site.turn-Site.start)))
    local rise = step*Site.pitch/(2*Site.steps)
    return dx<0 and Site.pitch-rise or rise
end

function Site.height(level,x,z)
    if level<0 or level>Site.top or not Site.inside(x,z) then return end
    local depth = z-Site.z
    if level<Site.top and depth>=Site.start and depth<=Site.back then
        for _,axis in ipairs(Site.cores) do
            local dx = x-Site.x-axis
            if math.abs(dx)<=Site.width then return Site.base(level)+Site.rise(dx,depth) end
        end
    end
    return Site.base(level)
end

function Site.ground(x,z)
    if x>=611 and x<=685 and z>=11795 and z<=11869 then
        return Site.height(0,x,z) or 0.03
    end
    if x>=606 and x<=690 and (math.abs(z-11805)<4 or x<611 and math.abs(z-11842)<4) then
        return 0.03
    end
end

-- The top storey belongs to the staff. Visitors only reach the lobbies in front of its stairs and its lift.
function Site.internal(level,x,z)
    if level~=Site.top or not Site.inside(x,z) then return false end
    local u,v = x-Site.x,z-Site.z
    for _,axis in ipairs(Site.cores) do
        if math.abs(u-axis)<=Site.width and v>=Site.lock.stairs and v<=Site.back then return false end
    end
    return math.abs(u-Site.lift.x)>Site.lock.half or v<Site.back or v>Site.lock.lift
end

function Site.advance(player,previousZ)
    if not Site.inside(player.x,player.z) then return end
    local start = Site.z+Site.start
    if previousZ and (previousZ<start)~=(player.z<start) then
        for _,axis in ipairs(Site.cores) do
            local dx = player.x-Site.x-axis
            if dx<0 and dx>=-Site.width then
                local n = player.state.floor or 0
                player.state.floor = math.max(0,math.min(Site.top,n+(player.z<start and 1 or -1)))
            end
        end
    end
    return true
end

return Site
