@lazyglobal off.

global ShSpec is 0.
global ShSpList is list(33, 34, 50, 51, 53, 63, 167).
global ShHsL is "".
global ShSpT is 0.
global ShSpV is V(0, 0, 0).
global ShSpG is V(0, 0, 0).
global ShSpEi is list(0, 0, 0).
global ShCgSt is list(1411.2, 1411.2, 507.3).
global ShCgLm is list(1076.7, 1100).
global ShDmLf is 0.0111.
global ShDmFc is 18.
global ShDmN is 0.
global ShDmA is false.
global ShDmG is false.
global ShDmE is list(false, false).
global ShDmQ is list(0, 0, 0).
global ShDmT is list(-1, -1, -1).

function ShAccel {
    local dt is time:seconds - ShSpT.
    if dt < 0.15 return.
    local vo is ship:velocity:orbit.
    if dt < 3 {
        local pl is (latlng(90, 0):position - body:position):normalized.
        local rv is ship:position - body:position.
        local cr is vcrs(pl, rv).
        local kk is vdot(vo - ship:velocity:surface, cr) / max(1, cr:sqrmagnitude).
        local ac is (vo - ShSpV) / dt + up:vector * (body:mu / rv:sqrmagnitude).
        if altitude < 100000 set ac to ac + vcrs(pl, vo) * kk.
        local fc is ship:facing.
        set ShSpG to V(vdot(ac, fc:starvector), vdot(ac, fc:topvector), vdot(ac, fc:forevector)) / 9.80665.
    }
    set ShSpT to time:seconds.
    set ShSpV to vo.
}

function ShSpEntry {
    if time:seconds < ShSpEi[0] return.
    local tt is time:seconds.
    local rv is ship:position - body:position.
    local vv is ship:velocity:orbit.
    local ok is periapsis < 80000 and altitude > 80000.
    if ShBurn {
        set vv to vv + ShVgo.
        set ok to ShHpT < 80000.
    } else if ShMM < 303 {
        set ok to ShLoaded and ShHpT < 80000 and ShTig > time:seconds.
        if ok {
            set tt to ShTig.
            set rv to positionat(ship, tt) - body:position.
            set vv to velocityat(ship, tt):orbit + ShDvVec(tt).
        }
    }
    if ok {
        local a is ShEnFly(tt, rv, vv).
        set ShSpEi to list(time:seconds + 1, a[1], a[0]).
    } else set ShSpEi to list(time:seconds + 1, 0, 0).
}

function ShSpMs {
    parameter t.
    local x is max(0, floor(t)).
    return ShPadL(floor(x / 60), 3) + ":" + Sh2(mod(x, 60)).
}

function ShSpHead {
    parameter n, t.
    ShSet(1, ShPut(ShPut(ShPut("", 2, ShMM + "1/" + n + "/"), 20, t), 39, ShClock(time:seconds - ShT0))).
}

function ShSpMap {
    parameter k, fw, rt, sc, vis.
    local c is 27 + rt * sc / 10.
    local rr is 21 - fw * sc / 17.
    ShMove(k, vis and c > 17 and c < 41 and rr > 6 and rr < 23.5, c, rr).
}

function ShDrawHsit {
    ShSpHead("050", "HORIZ SIT").
    local uu is up:vector.
    local tp is ShTaPt[0]:position.
    local fx is vxcl(uu, ShTaPt[1]:position - tp):normalized.
    local ry is vxcl(fx, vxcl(uu, ShTaPt[2]:position - tp)):normalized.
    local vs is ship:velocity:surface.
    local gt is vxcl(uu, vs).
    local vh is max(1, gt:mag).
    local fd is choose gt:normalized if vh > 5 else vxcl(uu, ship:facing:forevector):normalized.
    local rd is vcrs(uu, fd):normalized.
    local ds is vxcl(uu, tp):mag.
    local sc is 0.
    for x in list(6000, 12000, 25000, 50000, 100000, 200000, 400000, 800000, 1600000) {
        if sc = 0 and ds < x set sc to 235 / x.
    }
    if sc = 0 set sc to 235 / 3200000.
    local ta is ShMM = 305.
    ShMove("ship", true, 27, 21).
    ShSpMap("rw", vdot(tp, fd), vdot(tp, rd), sc, true).
    for i in range(0, 5) {
        local pt is tp - fx * (ShTaXf * (i + 1) / 5).
        ShSpMap("c" + i, vdot(pt, fd), vdot(pt, rd), sc, ta).
    }
    local hc is tp - fx * ShTaXf + ry * (ShTaSg * ShTaRh).
    local px is round(2 * ShTaRh * sc).
    local hx is 27 + vdot(hc, rd) * sc / 10.
    local hr is 21 - vdot(hc, fd) * sc / 17.
    ShHac(ta and ShTaPh < 3 and px > 7 and hx - px / 20 > 17 and hx + px / 20 < 41 and hr - px / 34 > 6 and hr + px / 34 < 24, hx, hr, px).
    local bk is arctan2(-vdot(ship:facing:starvector, uu), vdot(ship:facing:topvector, uu)).
    local wr is 9.81 * tan(ShLim(bk, -75, 75)) / vh.
    for i in range(1, 4) {
        local an is wr * i * 20 * constant:radtodeg.
        local f1 is vh * i * 20.
        local r1 is 0.
        if abs(an) > 1 {
            set f1 to vh * sin(an) / wr.
            set r1 to vh * (1 - cos(an)) / wr.
        }
        ShSpMap("p" + i, f1, r1, sc, vh > 60).
    }
    ShSet(21, ShPut("", 20, ShPadL(ShFix(ShSpG:y, 1), 4))).
    ShSet(5, "").
    ShSet(7, "KSC SITE").
    ShSet(8, "PRI KSC15").
    ShSet(6, ShPut("", 46, ShHsL)).
    ShSet(20, ShPut("", 46, ShHsL)).
    ShSet(10, "TAEM TGT").
    ShSet(11, "G&N " + (choose (choose "R" if ShTaSg < 0 else "L") + " " + (choose "OVHD" if ShTaPs > 180 else "STRT") if ta and ShTaPh < 3 else "")).
    ShSet(13, "RNG " + ShPadL(ShFix((choose max(0, ShTaR) if ta else ds) / 1000, 1), 7)).
    ShSet(14, "H   " + ShPadL(ShFix(max(0, altitude) / 1000, 1), 7)).
    ShSet(15, "SCL " + ShPadL(round(235 / sc / 1000), 7)).
    local go is ta and ShTaPh >= 1 and ShTaPh < 5.
    ShMove("vi", go and ShTaPh = 1 and ShTaHt < 20, 23 + ShLim(ShTaHt, 0, 10) / 10 * 17, 2).
    local xe is choose ShTaRr / 1500 if ShTaPh = 2 else ShTaY * -1 / 750.
    ShMove("hs", go and ShTaPh > 1, 31.5 + ShLim(xe, -1, 1) * 8.5, 2).
    ShSet(4, ShPut("", 22, choose "" if not go else choose " 0       5       10 S" if ShTaPh = 1 else choose "1.5K     0      1.5K" if ShTaPh = 2 else "750      0      750")).
    local fs is choose 1500 if ShTaPh < 3 else 300.
    ShMove("cd", go, 45, 13 - ShLim((ShTaHr - ShTaH) / fs, -1, 1) * 7).
    set ShHsL to choose "" if not go else choose "1.5K" if fs = 1500 else "300".
}

function ShHac {
    parameter vis, c, rr, px.
    local m is ShMk["hac"].
    if m[2] <> vis {
        set m[2] to vis.
        set m[0]:style:bg to ShIm + "" + (choose "m_hac" if vis else "none").
    }
    if vis {
        set m[0]:style:width to round(px * ShScl).
        set m[0]:style:height to round(px * ShScl).
        set m[0]:style:margin:left to round((31 + 10 * c - px / 2) * ShScl) - m[4].
        set m[0]:style:margin:top to round((34 + 17 * rr - px / 2) * ShScl) - m[3].
    }
}

function ShSpSurf {
    parameter nm, sd.
    for p in ship:partsnamed("benjee10.shuttle." + nm) {
        if sd = 0 or vdot(p:position - ship:position, ship:facing:starvector) * sd > 0 {
            local s is "".
            local md is p:getmodule("ModuleControlSurface").
            for ax in list("pitch", "roll", "yaw") {
                set s to s + (choose (choose "* " if not md:getfield(ax) else "- ") if md:hasfield(ax) else "M ").
            }
            return s.
        }
    }
    return "M M M ".
}

function ShDrawCtl {
    ShSpHead("053", "CONTROLS").
    ShSet(4, " AERO          CMD    P R Y").
    local n is 6.
    for x in list(list("L OB", "elevon2", -1, 1.67), list("L IB", "elevon1", -1, 2.84), list("R IB", "elevon1", 1, 2.84), list("R OB", "elevon2", 1, 1.67), list("BDY FLP", "bodyFlap", 0, 0), list("RUD", "rudder", 0, 0)) {
        local dg is choose 0 if not ShTaOn else choose 35 * ShTaU[2] if x[0] = "RUD" else choose -20 * ShTaU[0] if x[0] = "BDY FLP" else 35 * ShLim(-ShTaU[0] - x[2] * x[3] * ShTaU[1], -1, 1).
        ShSet(n, "   " + x[0]:padright(9) + ShSgn(dg, 5, 1) + "    " + ShSpSurf(x[1], x[2])).
        set n to n + 1.
    }
    ShSet(12, "   SPD BRK   " + ShPadL(round(100 * max(0, ShTaSb)), 5)).
    ShSet(15, " RGA     P " + ShSgn(ShTaRt[0], 5, 1) + "  R " + ShSgn(ShTaRt[1], 5, 1) + "  Y " + ShSgn(ShTaRt[2], 5, 1)).
    ShSet(16, " AA     NY " + ShSgn(ShSpG:x, 5, 2) + " NZ " + ShSgn(ShSpG:y, 5, 2)).
    ShSet(18, " FCS       " + (choose "AERO" if ShTaOn else choose "RCS" if rcs else "OFF")).
}

function ShDrawPbd {
    ShSpHead("063", "PL BAY DOORS").
    local s is choose "OP" if bays else "CL".
    ShSet(6, ShPut("", 23, "OP/CL")).
    ShSet(8, "  STBD DOOR           " + s).
    ShSet(10, "  PORT DOOR           " + s).
    ShSet(15, ShPut("", 21, "OPEN  15" + (choose "*" if bays else ""))).
    ShSet(17, ShPut("", 20, "CLOSE  17" + (choose "*" if not bays else ""))).
}

function ShBay {
    parameter op.
    if bays <> op {
        if op bays on.
        else bays off.
    }
    if bays <> op {
        for p in ship:partsnamed("benjee10.shuttle.midFuselage") {
            if p:hasmodule("ModuleAnimateGeneric") {
                local md is p:getmodule("ModuleAnimateGeneric").
                if md:allactionnames:length > 0 md:doaction(md:allactionnames[0], true).
            }
        }
    }
    if bays <> op set ShMsg to "PLBD INOP".
    ShLog("PLBD " + (choose "OPEN" if op else "CLOSE") + (choose " OK" if bays = op else " INOP")).
}

function ShSpItem {
    parameter n, vals.
    if ShSpec = 51 ShDmItem(n, vals).
    else if ShSpec = 34 ShTgItem(n, vals).
    else if ShSpec = 63 and vals:length = 0 and (n = 15 or n = 17) {
        if n = 17 or (ShMM >= 105 and ShMM < 302 and altitude > 80000 and not ShBurn) or ship:status = "LANDED" or (ship:status = "PRELAUNCH" and not ShCounting) ShBay(n = 15).
        else set ShMsg to "PLBD OP INH".
    } else ShErr().
}

function ShDrawRel {
    ShSpHead("033", "REL NAV").
    local tg is 0.
    if hastarget {
        set tg to target.
        if not tg:istype("Vessel") and not tg:istype("Body") set tg to tg:ship.
        if tg:istype("Body") set tg to 0.
    }
    if tg = 0 {
        ShSet(5, "  NO TARGET").
        for i in range(6, 20) ShSet(i, "").
        return.
    }
    local rv is ship:position - body:position.
    local ro is tg:position - body:position.
    local dr is tg:position - ship:position.
    local dv is tg:velocity:orbit - ship:velocity:orbit.
    local rn is max(0.1, dr:mag).
    local lu is dr / rn.
    local ho is vcrs(ro, tg:velocity:orbit):normalized.
    local hs is vcrs(rv, ship:velocity:orbit):normalized.
    local ph is vang(rv, ro).
    if vdot(vcrs(rv, ro), hs) < 0 set ph to 360 - ph.
    local yy is vdot(rv, ho).
    local yd is vdot(ship:velocity:orbit, ho).
    local nd is vcrs(ho, hs).
    local tn is 0.
    if nd:mag > 0.00001 {
        local un is vang(rv, nd).
        if vdot(vcrs(rv, nd), hs) < 0 set un to 180 - un.
        set tn to mod(un, 180) / 360 * ship:orbit:period.
    }
    local fc is ship:facing.
    local ex is arcsin(ShLim(vdot(lu, fc:topvector), -1, 1)).
    local ez is arctan2(vdot(lu, fc:starvector), vdot(lu, fc:forevector)).
    local om is (dv - lu * vdot(dv, lu)) / rn * 1000.
    local big is rn >= 10000.
    ShSet(3, "  TGT  " + tg:name:padright(30):substring(0, 30)).
    ShSet(5, "          NAV").
    ShSet(7, "  RNG  " + ShPadL(choose ShFix(rn / 1000, 2) if big else round(rn), 9) + (choose " KM" if big else " M ") + "   EL   " + ShSgn(ex, 6, 1)).
    ShSet(8, "  RDOT " + ShSgn(vdot(dv, lu), 8, 2) + "      AZ   " + ShSgn(ez, 6, 1)).
    ShSet(9, "  θ    " + ShPadL(ShFix(ph, 2), 9) + "      ωP   " + ShSgn(ShLim(vdot(om, fc:topvector), -99.9, 99.9), 6, 1)).
    ShSet(10, "  Y    " + ShSgn(yy / 1000, 8, 2) + "      ωR   " + ShSgn(ShLim(vdot(om, fc:starvector), -99.9, 99.9), 6, 1)).
    ShSet(11, "  YDOT " + ShSgn(yd, 8, 2)).
    ShSet(12, "  NODE  " + ShClock(tn):substring(4, 8)).
    ShSet(15, "  TGT  HA " + ShPadL(round(tg:orbit:apoapsis / 1000), 5) + "  HP " + ShPadL(round(tg:orbit:periapsis / 1000), 5)).
    ShSet(16, "  ORB  HA " + ShPadL(round(apoapsis / 1000), 5) + "  HP " + ShPadL(round(periapsis / 1000), 5)).
    ShSet(18, "  REL INCL " + ShPadL(ShFix(vang(ho, hs), 2), 6)).
}

function ShDkF {
    parameter no, b, y, n.
    return choose "  M" if no else choose y if b else n.
}

function ShDrawDock {
    ShSpHead("167", "DOCKING STATUS").
    local st is "".
    for p in ship:dockingports {
        if p:name <> "ht.grappleFixture" and (st = "" or p:state:contains("Docked") or p:state:contains("Acquire")) set st to p:state.
    }
    local no is st = "".
    local dk is st:contains("Docked") or st:contains("PreAttached").
    local cp is dk or st:contains("Acquire").
    ShSet(4, " CONTACT      " + ShDkF(no, cp, " ON", "OFF")).
    ShSet(5, " CAPTURE      " + ShDkF(no, cp, " ON", "OFF")).
    ShSet(6, " RNG ALGN     " + ShDkF(no, dk, " ON", "OFF")).
    ShSet(9, " UNDOCK CMPLT " + ShDkF(no, not cp, " ON", "OFF")).
    ShSet(10, " RDY TO HOOK  " + ShDkF(no, cp and not dk, " ON", "OFF")).
    ShSet(12, " HK1 IND      " + ShDkF(no, dk, " CL", " OP")).
    ShSet(13, " HK2 IND      " + ShDkF(no, dk, " CL", " OP")).
}

function ShCgRes {
    parameter i.
    for p in ship:partsnamedpattern("^benjee10.shuttle." + (choose "forwardFuselage" if i = 2 else choose "midFuselage" if i = 3 else "aftFuselage")) {
        for rq in p:resources {
            if rq:name = (choose "LiquidFuel" if i = 0 or i = 3 else "MonoPropellant") return rq.
        }
    }
    return 0.
}

function ShCgAmt {
    parameter i.
    local rq is ShCgRes(i).
    return choose 0 if rq = 0 else rq:amount.
}

function ShCgNow {
    local p is ship:partsnamedpattern("^benjee10.shuttle.forwardFuselage").
    local pa is ship:partsnamedpattern("^benjee10.shuttle.aftFuselage").
    if p:length = 0 or pa:length = 0 return 0.
    local ax is (p[0]:position - pa[0]:position):normalized.
    return 238 + (2.88 + vdot(p[0]:position, ax)) / 19.07 * 1290.3.
}

function ShCgPost {
    local x is ShCgNow().
    local m is ship:mass.
    local dm is 0.
    if (ShMM = 301 or ShMM = 302) and ShLoaded {
        local dv is choose ShVgo:mag if ShBurn else sqrt(ShDv[0] ^ 2 + ShDv[1] ^ 2 + ShDv[2] ^ 2).
        local ve is 316 * 9.80665.
        for en in ship:partsnamed(ShPnOms) set ve to en:visp * 9.80665.
        set dm to m * (1 - constant:e ^ (-dv / ve)).
    }
    return list(m - dm, (m * x - dm * ShCgSt[0]) / (m - dm), dm).
}

function ShDmRs {
    parameter dm.
    return dm * 1.1 / ShDmLf + max(0, ShDmFc - ShCgAmt(3)).
}

function ShDmPlan {
    local c is ShCgPost().
    set ShDmQ to list(0, 0, 0).
    if c[1] = 0 return.
    if c[1] > ShCgLm[1] {
        local nd is c[0] * (c[1] - ShCgLm[1] + 2) / (ShCgSt[0] - ShCgLm[1] + 2).
        local lf is min(nd / ShDmLf, max(0, ShCgAmt(0) - ShDmRs(c[2]))).
        local am is min((nd - lf * ShDmLf) / 0.004, max(0, ShCgAmt(1) - 30)).
        set ShDmQ to list(ceiling(lf / 3.6 - 0.01), ceiling(am / 4 - 0.01), 0).
    } else if c[1] < ShCgLm[0] {
        local nd is c[0] * (ShCgLm[0] + 2 - c[1]) / (ShCgLm[0] + 2 - ShCgSt[2]).
        set ShDmQ[2] to ceiling(min(nd / 0.004, max(0, ShCgAmt(2) - 10)) / 4).
    }
    set ShDmE to list(ShDmQ[1] > 0, ShDmQ[2] > 0).
}

function ShCgChk {
    local x is ShCgPost()[1].
    if x > ShCgLm[1] return "X CG AFT LIM".
    if x > 0 and x < ShCgLm[0] return "X CG FWD LIM".
    return "".
}

function ShDmSw {
    parameter i, on.
    local nm is (choose "start " if on else "stop ") + (list("oms", "aft rcs", "fwd rcs"))[i] + " dump".
    for p in ship:partsnamedpattern("^benjee10.shuttle." + (choose "forwardFuselage" if i = 2 else "aftFuselage")) {
        for k in range(0, p:modules:length) {
            if p:modules[k] = "ModuleResourceConverter" {
                local md is p:getmodulebyindex(k).
                if md:hasaction(nm) {
                    md:doaction(nm, true).
                    return true.
                }
            }
        }
    }
    return false.
}

function ShDmStop {
    for i in range(0, 3) {
        if ShDmT[i] >= 0 ShDmSw(i, false).
        set ShDmT[i] to -1.
    }
    set ShDmG to false.
    set ShDmA to false.
}

function ShDmGo {
    parameter l.
    if ShMM < 301 or ShMM > 304 or ShBurn or (ShMM < 303 and not ShLoaded) {
        ShErr().
        return.
    }
    if warp > 0 set warp to 0.
    for i in l {
        local am is ShCgAmt(i).
        local rs is choose ShDmRs(ShCgPost()[2]) if i = 0 else 0.
        local tg is max(rs, am - ShDmQ[i] * (choose 3.6 if i = 0 else 4)).
        if am - tg > 0.5 set ShDmT[i] to tg.
    }
    ShDmNx().
    if not ShDmG set ShDmA to false.
}

function ShDmNx {
    set ShDmG to false.
    for i in range(0, 3) {
        if ShDmT[i] >= 0 {
            if ShDmSw(i, true) {
                set ShDmN to i.
                set ShDmG to true.
                return.
            }
            set ShDmT[i] to -1.
            set ShMsg to "DUMP INOP".
        }
    }
}

function ShDmRun {
    if not ShDmG return.
    if warp > 0 set warp to 0.
    local i is ShDmN.
    local am is ShCgAmt(i).
    set ShDmQ[i] to max(0, (am - ShDmT[i]) / (choose 3.6 if i = 0 else 4)).
    if am > ShDmT[i] + 0.2 and not ShBurn return.
    ShDmSw(i, false).
    set ShDmT[i] to -1.
    set ShDmQ[i] to 0.
    if ShBurn set ShDmG to false.
    else ShDmNx().
    if not ShDmG {
        ShDmStop().
        set ShMsg to ShCgChk().
        ShLog("DUMP CPLT xcg " + round(ShCgNow(), 1) + " m " + round(ship:mass, 2)).
    }
}

function ShDmItem {
    parameter n, vals.
    local av is choose abs(vals[0]) if vals:length = 1 else 0.
    if vals:length > 1 or ShMM < 301 or ShMM > 304 ShErr().
    else if n = 6 and vals:length = 0 set ShDmA to true.
    else if n = 7 and vals:length = 0 and ShDmA {
        local l is list().
        if ShDmQ[0] > 0 l:add(0).
        if ShDmE[0] l:add(1).
        if ShDmE[1] l:add(2).
        ShDmGo(l).
    } else if n = 8 and vals:length = 0 ShDmStop().
    else if n = 9 and vals:length = 1 and av <= 100 and not ShDmG set ShDmQ[0] to av.
    else if n = 13 and vals:length = 0 and not ShDmG set ShDmE[0] to not ShDmE[0].
    else if n = 14 and vals:length = 1 and av <= 100 and not ShDmG set ShDmQ[1] to av.
    else if n = 15 and vals:length = 0 and not ShDmG set ShDmE[1] to not ShDmE[1].
    else if n = 16 and vals:length = 1 and av <= 100 and not ShDmG set ShDmQ[2] to av.
    else ShErr().
}

function ShDrawOvr {
    ShSpHead("051", "OVERRIDE").
    local c is ShCgPost().
    ShSet(3, " PRPLT DUMP").
    ShSet(5, "  OMS DUMP                X CG").
    ShSet(6, "   ARM          6" + (choose "*" if ShDmA else " ") + "        CUR     " + ShPadL(ShFix(ShCgNow(), 1), 6)).
    ShSet(7, "   START        7" + (choose "*" if ShDmG else " ") + "        LDG     " + ShPadL(ShFix(c[1], 1), 6) + (choose " ↑" if c[1] > ShCgLm[1] else choose " ↓" if c[1] < ShCgLm[0] else "")).
    ShSet(8, "   STOP         8         FWD LIM " + ShPadL(ShFix(ShCgLm[0], 1), 6)).
    ShSet(9, "  9 QUAN/SIDE" + ShPadL(round(ShDmQ[0]), 4) + "         AFT LIM " + ShPadL(ShFix(ShCgLm[1], 1), 6)).
    ShSet(10, "  OMS DUMP TTG" + ShPadL(round(ShDmQ[0] * 2), 4)).
    ShSet(12, "  AFT RCS 13 " + (choose " ENA" if ShDmE[0] else " INH") + "         OMS QTY " + ShPadL(round(ShCgAmt(0) / 3.6), 4)).
    ShSet(13, "  14 TIME    " + ShPadL(round(ShDmQ[1]), 4) + "         AFT RCS " + ShPadL(round(ShCgAmt(1) / 2), 4)).
    ShSet(15, "  FWD RCS 15 " + (choose " ENA" if ShDmE[1] else " INH") + "         FWD RCS " + ShPadL(round(ShCgAmt(2) / 2), 4)).
    ShSet(16, "  16 TIME    " + ShPadL(round(ShDmQ[2]), 4)).
}

function ShDrawSpec {
    if ShSpec = 50 ShDrawHsit().
    else if ShSpec = 51 ShDrawOvr().
    else if ShSpec = 53 ShDrawCtl().
    else if ShSpec = 63 ShDrawPbd().
    else if ShSpec = 33 ShDrawRel().
    else if ShSpec = 34 ShDrawTgt().
    else ShDrawDock().
}
