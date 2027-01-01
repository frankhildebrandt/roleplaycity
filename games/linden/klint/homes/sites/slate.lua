-- Slate Row: brick walk-ups from 1890 to 1930, five flights, shops below and roofs people actually use.
local function tenement(p)
    p.district,p.kind,p.style,p.w,p.d = "Slate Row","tenement","tenement",p.w or 17.9,p.d or 18.24
    return p
end

return {
    tenement{number=1,id="slate-mason-2",address="2 Mason Street",x=-244,front=11699,facing=-1,d=24.24,spacious=true,seed=138,class="arm",
        ground={"F1 H1 F2","F1 S1 H1 F1"},upper={{"F2 F2","F1 S1 F2"},{"F1 F3","F1 S1 F2"}},floors=5,roof=true},
    tenement{number=2,id="slate-mason-6",address="6 Mason Street",x=-206,front=11699,facing=-1,seed=305,class="mittel",
        ground={"R3 H1 R2","W1 S1 H1 F3"},upper={{"F3 F3","F1 S1 F4"},{"F4 F2","F1 S1 F4"}},floors=5,roof=true},
    tenement{number=3,id="slate-chain-3",address="3 Chain Street",x=-226,front=11773,facing=1,seed=167,class="mittel",
        ground={"R3 H1 R2","F2 S1 H1 C2"},upper={{"M3 F3","F2 S1 M3g"},{"U3 F3","F2 S1 U3"}},floors=4,roof=true},
    tenement{number=4,id="slate-chain-6",address="6 Chain Street",x=-226,front=11795,facing=-1,seed=443,class="arm",raised=1,
        ground={"F2 H1 F3","F2 S1 H1 F2"},upper={{"F2 F2 F2","F2 S1 F3"}},floors=5,cellar={"F2 X1 F3","C1 X1 S1 W1 F2"}},
    tenement{number=5,id="slate-chain-8",address="8 Chain Street",x=-206,front=11795,facing=-1,w=11.9,seed=258,class="slum",
        ground={"R2 H1 F1","S1 H1 B2"},upper={{"F2 F2","S1 F1 F2"}},floors=5,roof=true},
    tenement{number=6,id="slate-cut-9",address="9 East Cut Avenue",x=-206,front=11869,facing=1,w=11.9,seed=341,class="arm",raised=1,
        ground={"F2 H1 F1","S1 H1 F2"},upper={{"F2 F2","S1 F3"}},floors=5,cellar={"F2s X1 F1s","S1 X1 C2"}},
    tenement{number=7,id="slate-cut-17",address="17 East Cut Avenue",x=-92,front=11869,facing=1,seed=506,class="arm",
        ground={"R2 H1 R3","B1 C2 S1 H1 F1"},upper={{"F3 F1 F2","F3 S1 F2"},{"F3m F3","F3 S1 F2"}},floors=5,roof=true},
    tenement{number=8,id="slate-chain-12",address="12 Chain Street",x=-92,front=11795,facing=-1,seed=97,class="mittel",
        ground={"F2 H1 F3","W2 S1 H1 F2"},upper={{"F3 F3","F2 S1 F3"}},floors=5,roof=true},
    tenement{number=9,id="slate-chain-union",address="4 Chain Street",x=-244,front=11795,facing=-1,seed=191,class="mittel",
        shop={"tenement",1},ground={"R4 H1 R1","C2 S1 H1 W2"},upper={{"F3 F3","F2 S1 F3"}},floors=4,roof=true},
    tenement{number=10,id="slate-chain-bennett",address="14 Chain Street",x=-110,front=11795,facing=-1,seed=420,class="mittel",
        shop={"tenement",3},ground={"R1 H1 R4","F2 S1 H1 B2"},upper={{"F2 F4","F2 S1 F3"}},floors=4,roof=true},
}
