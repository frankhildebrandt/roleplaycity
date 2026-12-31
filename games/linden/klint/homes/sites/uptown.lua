-- Gilt Terrace and Crown Point: limestone houses at the park and one tower with express lifts.
local function terrace(p)
    p.district,p.kind,p.style,p.d,p.balconies = p.district or "Gilt Terrace",p.kind or "apartments","luxury",18.24,p.balconies or "all"
    return p
end

return {
    terrace{number=80,id="gilt-mason-36",address="36 Mason Street",x=571,front=11699,facing=-1,w=35,seed=71,class="gehoben",
        ground={"R4 H1 G2 R5","F4 B1 S1 E1 H1 W1 F3"},upper={{"F6r F6","F5 S1 E1 F5"},{"F4 F4 F4","F5 S1 E1 F5"}},floors=5,roof=true},
    terrace{number=81,id="gilt-cut-37",address="37 East Cut Avenue",x=571,front=11869,facing=1,w=35,seed=26,class="gehoben",
        ground={"F4 F1m H1 F2 F4","F4 S1 E1 H1 B1 F4"},upper={{"F4 F4 F4","F4 S1 E1 F3 F3"}},floors=4,roof=true},
    terrace{number=82,id="gilt-chain-27",address="27 Chain Street",x=667,front=11773,facing=1,w=34,seed=49,class="gehoben",above=9,base=4.2,
        ground={"B1 H1 V9","S1 E1 V9"},hall={0,2},upper={{"F4 F4 F3","S1 E1 F4 F5"},{"F3 F4 F4","S1 E1 F5 F4"}},floors=5,roof=true},
    terrace{number=83,id="gilt-civic-29",address="29 Civic Avenue",x=667,front=11965,facing=1,w=34,seed=94,class="gehoben",above=8,base=4.2,
        ground={"B1 H1 V9","S1 E1 V9"},hall={0,2},upper={{"F5 F2m F4","S1 E1 F4 F5"},{"F3 F4 F4","S1 E1 F4 F5"}},floors=5,roof=true},
    terrace{number=84,id="crown-ravenmere-24",district="Crown Point",kind="tower",address="24 Ravenmere Drive",x=667,front=12179,facing=-1,w=36,seed=142,class="gehoben",
        ground={"R4 H1 G2 R5","X5 X1 E1 H1 B1 W1 X2"},upper={{"F6 F6","F5 X1 E1 F5"},{"F4 F4 F4","F5 X1 E1 F5"}},
        penthouse={"F6r F6r","F5r X1 E1 F5r"},floors=6,served={2,5,8,12,16,20},storeys=20},
}
