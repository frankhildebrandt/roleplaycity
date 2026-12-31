-- Spindle Yard, Press Lane and Mist Wharf: old factory floors with tall windows, four metres from slab to slab.
local function loft(p)
    p.kind,p.style,p.d,p.loft = p.kind or "loft",p.style or "loft",p.d or 18.24,p.style==nil
    return p
end

return {
    loft{number=70,id="spindle-civic-26",district="Spindle Yard",address="26 Civic Avenue",x=1042,front=11987,facing=-1,w=17.9,seed=94,class="gehoben",
        ground={"R1 H1 R2","B1 S1 H1 F1"},upper={{"F2 F2","F1 S1 F2"}},floors=5,roof=true},
    loft{number=71,id="spindle-civic-28",district="Spindle Yard",address="28 Civic Avenue",x=1060,front=11987,facing=-1,w=17.9,seed=31,class="mittel",
        ground={"R1 H1 R2","C1 S1 H1 F1"},upper={{"F1 F1 F2","F1 S1 F2"}},floors=5,roof=true},
    loft{number=72,id="spindle-ravenmere-36",district="Spindle Yard",address="36 Ravenmere Drive",x=1042,front=12179,facing=-1,w=17.9,seed=55,class="mittel",
        ground={"R1 H1 R2","F1 S1 H1 W1"},upper={{"M2 M2","F1 S1 F2"},{"U2 U2","F1 S1 F2"}},floors=4,roof=true},
    loft{number=73,id="press-chain-16",district="Press Lane",address="16 Chain Street",x=178,front=11795,facing=-1,w=17.9,seed=150,class="mittel",
        ground={"R2 H1 R1","B1 S1 H1 F1"},upper={{"F2 F2","F1 S1 F2"}},floors=5,roof=true},
    loft{number=74,id="press-civic-13",district="Press Lane",address="13 Civic Avenue",x=178,front=11965,facing=1,w=17.9,seed=83,class="gehoben",
        ground={"R1 H1 R2","W1 S1 H1 F1"},upper={{"F1 F3","F1 S1 F2"},{"F2 F2","F1 S1 F2"}},floors=5,roof=true},
    loft{number=75,id="press-cut-signal",district="Press Lane",address="6 East Cut Lane",x=236,front=11891,facing=-1,w=17.9,seed=121,class="mittel",
        shop={"loft",2},ground={"R3 H1","C1 F1 S1 H1"},upper={{"F2 F2","F2 S1 F1"}},floors=4,roof=true},
    loft{number=76,id="press-chain-20",district="Press Lane",kind="hotel",address="20 Chain Street",x=245,front=11795,facing=-1,w=34,seed=46,class="mittel",
        ground={"R2 G1 H1 R2 R2","F1 W1 S1 H1 E1 F1 F1 F1"},
        upper={{"F1 F1 F1 F1 F1 F1 F1 F1","F1 F1 S1 F1 E1 F1 F1 F1"},{"F1 F1 F1 F1 F1 F1 F2g","F1 F1 S1 F1 E1 F1 F2"}},floors=5,roof=true},
    loft{number=77,id="mist-mason-17",district="Mist Wharf",kind="apartments",style="quay",address="17 Mason Street",x=475,front=11671,facing=1,w=35,seed=57,class="mittel",
        balconies="some",ground={"R3 H1 R3 F2 F3","F3 S1 E1 H1 B2 F4"},upper={{"F3 F3 F3 F3","F3 S1 E1 F4 F3"},{"F4 F2 F2 F4","F3 S1 E1 F3 F4"}},floors=4,roof=true},
}
