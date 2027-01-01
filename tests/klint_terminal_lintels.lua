local Terminal = require("games.linden.klint.airport.terminal")
local M = require("games.linden.scenery.materials")
local concrete = M.exterior(M.concrete)+0xa29d90
local iron = M.iron+0x3e4544
local function ignore() end
local function near(a,b) return math.abs(a-b)<1e-6 end

-- The two sides of each entrance belong to different cells. Horizon meshes use world coordinates.
local function check(wall,detail)
    local mesh = {triangle=ignore,tube=ignore,oval=ignore,joint=ignore,vertexCount=ignore,wallUV=ignore,plant=ignore,grass=ignore,still=ignore}
    local spans,posts = {},{}
    local lintel,header,roof
    function mesh:box(x,y,z,w,h,d,color,yaw)
        if detail<3 then x,z = x+self.x,z+wall end
        local left,right,low,high = x-w/2,x+w/2,y-h/2,y+h/2
        if yaw~=0 or right<82.2 or left>85.8 then return end
        if color==M.roof+0x505555 and near(math.abs(z-wall),d/2) then
            roof = left<82.285 and right>85.715 and low<6.405 and high>6.405
        end
        if not near(z,wall) then return end
        if color==concrete and y>4.615 then
            assert(near(low,4.615) and near(high,6.405) and near(d,0.43))
            spans[#spans+1] = {left,right}
        elseif color==M.concrete+0xb7b29f and near(x,84) then
            assert(near(left,82.285) and near(right,85.715) and near(d,0.28))
            lintel = {low=low,high=high}
        elseif color==iron and near(x,84) then
            assert(w>=3.43 and d>=0.28)
            header = {low=low,high=high}
        elseif color==iron and near(low,0) then
            assert(near(math.abs(x-84)-w/2,1.6),"Keep the 3.2 m opening clear")
            posts[#posts+1] = high
        end
    end
    for x=48,96,48 do
        local cell = {x=x,z=wall,solids={},seats={}}
        Terminal.populate(cell)
        mesh.x = x
        Terminal.draw(mesh,cell,detail)
    end
    table.sort(spans,function(a,b) return a[1]<b[1] end)
    assert(#spans>0 and spans[1][1]<=82.2 and spans[#spans][2]>=85.8)
    for i=2,#spans do
        local gap = spans[i][1]-spans[i-1][2]
        assert(near(gap,0),("Ironhook Z %d LOD %d concrete gap %.3f m"):format(wall,detail,gap))
    end
    assert(roof and lintel and near(lintel.high,4.615),"The band must join the lintel to the roof")
    assert(header and near(header.high,lintel.low) and near(header.low,2.854))
    assert(#posts==2 and near(posts[1],header.low) and near(posts[2],header.low))
end

for detail=0,3 do
    check(13056,detail)
    check(13104,detail)
end
print("Ironhook · street and apron lintels meet the 430 mm facade band at LOD 0–3")
