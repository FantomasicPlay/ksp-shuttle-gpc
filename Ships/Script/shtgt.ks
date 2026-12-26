@lazyglobal off.

global ShTgT is list(0, 0).
global ShTgOf is list(-0.5, 0, 0).
global ShTgNo is 0.
global ShTgFx is false.
global ShTgMn is list(0, 0, 0, 0, 0, 0).
global ShTgRl is list(0, 0, 0, 0, 0, 0, 0).
global ShTgEo is list().
global ShTgEt is list().
global ShTgT0 is 0.
global ShTgHr is 2.
global ShTgInc is 0.1.
global ShTgLead is 300.

function ShTgVs {
    if not hastarget return 0.
    local tg is target.
    if tg:istype("Body") return 0.
    if not tg:istype("Vessel") set tg to tg:ship.
    if tg:body:name <> body:name return 0.
    return tg.
}

function ShTgEl {
    parameter rv, vv.
    local rm is rv:mag.
    local sma is 1 / (2 / rm - vv:sqrmagnitude / body:mu).
    local ev is (rv * (vv:sqrmagnitude - body:mu / rm) - vv * vdot(rv, vv)) / body:mu.
    local ec is ev:mag.
    local px is choose ev / ec if ec > 0.000001 else rv / rm.
    local hh is vcrs(rv, vv):normalized.
    local py is vcrs(hh, px):normalized.
    local ea is arctan2(vdot(rv, py) / (sma * sqrt(1 - ec ^ 2)), vdot(rv, px) / sma + ec).
    return list(sma, ec, px, py, sqrt(body:mu / sma ^ 3) * constant:radtodeg, ea - ec * constant:radtodeg * sin(ea), hh).
}

function ShTgAt {
    parameter el, dt.
    local ec is el[1].
    local ma is mod(el[5] + el[4] * dt, 360).
    local ea is ma.
    for i in range(0, 5) set ea to ea - (ea - ec * constant:radtodeg * sin(ea) - ma) / (1 - ec * cos(ea)).
    local cc is cos(ea).
    local ss is sin(ea).
    local bb is sqrt(1 - ec ^ 2).
    return list((el[2] * (cc - ec) + el[3] * (bb * ss)) * el[0], (el[3] * (bb * cc) - el[2] * ss) * (el[0] * el[4] * constant:degtorad / (1 - ec * cc))).
}

function ShTgFr {
    parameter st.
    local zz is st[0]:normalized.
    local xx is vxcl(zz, st[1]):normalized.
    return list(xx, vxcl(xx, vcrs(zz, xx)):normalized, -zz).
}

function ShTgAng {
    parameter ra, rb, nh.
    local th is vang(ra, rb).
    return choose 360 - th if vdot(vcrs(ra, rb), nh) < 0 else th.
}

function ShTgLm {
    parameter ra, rb, tf, nh, nr, th.
    local ot is list().
    local r1 is ra:mag.
    local r2 is rb:mag.
    local ch is max(1, (rb - ra):mag).
    local sp is (r1 + r2 + ch) / 2.
    local l2 is max(0, 1 - ch / sp).
    local la is choose -sqrt(l2) if th > 180 else sqrt(l2).
    local tt is sqrt(2 * body:mu / sp ^ 3) * tf.
    local xs is list().
    if nr = 0 {
        local ta is arccos(la) * constant:degtorad + la * sqrt(1 - l2).
        local tb is (1 - la ^ 3) * 2 / 3.
        if tt <= tb * 1.02 return ot.
        xs:add(choose (ta / tt) ^ (2 / 3) - 1 if tt >= ta else (ta / tt) ^ (0.693147 / ln(ta / tb)) - 1).
    } else {
        local ka is ((nr + 1) * constant:pi / 8 / tt) ^ (2 / 3).
        local kb is (8 * tt / nr / constant:pi) ^ (2 / 3).
        xs:add((ka - 1) / (ka + 1)).
        xs:add((kb - 1) / (kb + 1)).
    }
    for xo in xs {
        local xx is xo.
        local yy is 1.
        local dx is 1.
        local i is 0.
        until i >= 10 or abs(dx) < 0.0000000001 {
            local om is 1 - xx * xx.
            set yy to sqrt(1 - l2 * om).
            local tn is ((arccos(ShLim(xx * yy + la * om, -1, 1)) * constant:degtorad + nr * constant:pi) / sqrt(om) - xx + la * yy) / om.
            local da is (3 * tn * xx - 2 + 2 * l2 * la * xx / yy) / om.
            local db is (3 * tn + 5 * xx * da + 2 * (1 - l2) * l2 * la / yy ^ 3) / om.
            local df is tn - tt.
            local dn is 2 * da * da - df * db.
            set dx to choose 0.05 if abs(dn) < 0.000001 else ShLim(2 * df * da / dn, -0.3, 0.3).
            set xx to ShLim(xx - dx, -0.98, 0.98).
            set i to i + 1.
        }
        if abs(dx) < 0.00000001 {
            set yy to sqrt(1 - l2 * (1 - xx * xx)).
            local gm is sqrt(body:mu * sp / 2).
            local ro is (r1 - r2) / ch.
            local vt is gm * sqrt(max(0, 1 - ro * ro)) * (yy + la * xx).
            local pa is la * yy - xx.
            local pb is ro * (la * yy + xx).
            ot:add(list(ra * (gm * (pa - pb) / r1 / r1) + vcrs(nh, ra) * (vt / r1 / r1), rb * (-gm * (pa + pb) / r2 / r2) + vcrs(nh, rb) * (vt / r2 / r2))).
        }
    }
    return ot.
}

function ShTgAim {
    parameter tt.
    local st is ShTgAt(ShTgEt, tt).
    local fr is ShTgFr(st).
    local of is (fr[0] * ShTgOf[0] + fr[1] * ShTgOf[1] + fr[2] * ShTgOf[2]) * 1000.
    return list(st[0] + of, st[1] + vcrs(vcrs(st[0], st[1]), of) / st[0]:sqrmagnitude).
}

function ShTgEv {
    parameter t1, tf, pl.
    local no is list(1e9, V(0, 0, 0), V(0, 0, 0), 0).
    if tf < 60 or t1 < 0 return no.
    local so is ShTgAt(ShTgEo, t1).
    local sd is ShTgAim(t1 + tf).
    local nh is ShTgEo[6].
    local rb is sd[0].
    local th is ShTgAng(so[0], rb, nh).
    if pl or abs(sin(th)) < 0.2 set rb to vxcl(nh, rb):normalized * rb:mag.
    else {
        set nh to vcrs(so[0], rb):normalized.
        if vdot(nh, ShTgEo[6]) < 0 set nh to -nh.
    }
    set th to ShTgAng(so[0], rb, nh).
    local nr is max(0, round((sqrt(body:mu / ((ShTgEo[0] + ShTgEt[0]) / 2) ^ 3) * constant:radtodeg * tf - th) / 360)).
    local lo is body:radius + min(90000, ShTgEo[0] * (1 - ShTgEo[1]) - body:radius - 1000).
    for s in ShTgLm(so[0], rb, tf, nh, nr, th) {
        local sma is 1 / (2 / so[0]:mag - s[0]:sqrmagnitude / body:mu).
        local pe is sma * (1 - sqrt(max(0, 1 - vcrs(so[0], s[0]):sqrmagnitude / body:mu / sma))).
        local cs is (s[0] - so[1]):mag + (sd[1] - s[1]):mag + ShTgHr * (t1 + tf) / 3600 + max(0, lo - pe).
        if cs < no[0] set no to list(cs, s[0] - so[1], sd[1] - s[1], (sd[0] - rb):mag).
    }
    return no.
}

function ShTgRef {
    parameter t1, tf, hh, fx.
    local b is ShTgEv(t1, tf, true).
    local k is 0.
    local ds is choose list(list(0, 1), list(0, -1)) if fx else list(list(1, -1), list(-1, 1), list(0, 1), list(0, -1), list(1, 0), list(-1, 0)).
    until hh < 2 or k > 110 {
        local g is false.
        for d in ds {
            local go is true.
            until not go {
                set go to false.
                local ta is t1 + d[0] * hh.
                if ta >= ShTgLead or fx {
                    local c is ShTgEv(ta, tf + d[1] * hh, true).
                    set k to k + 1.
                    if c[0] < b[0] {
                        set b to c.
                        set t1 to ta.
                        set tf to tf + d[1] * hh.
                        set g to true.
                        set go to k < 110.
                    }
                }
            }
        }
        if not g set hh to hh / 3.
    }
    ShDraw().
    return list(b[0], t1, tf).
}

function ShTgFind {
    parameter fx.
    local ah is (ShTgEo[0] + ShTgEt[0]) / 2.
    local nh is sqrt(body:mu / ah ^ 3) * constant:radtodeg.
    local vh is sqrt(body:mu / ah).
    local nt is ShTgEt[4].
    local pp is 360 / ShTgEo[4].
    local bj is list().
    for j in range(0, 31) bj:add(list(1e9, 0, 0)).
    for i in range(0, choose 1 if fx > 0 else 60) {
        local t1 is choose fx if fx > 0 else ShTgLead + i * pp / 6.
        local ph is ShTgAng(ShTgAt(ShTgEo, t1)[0], ShTgAt(ShTgEt, t1)[0], ShTgEo[6]).
        for j in range(1, 31) {
            local tf is (180 * j - ph + 360 * round((nt * 180 * j / nh - 180 * j + ph) / 360)) / nt.
            if tf > 60 {
                local es is vh * abs((nh * tf / 180 / j) ^ (2 / 3) - 1) + ShTgHr * (t1 + tf) / 3600.
                if mod(j, 2) = 0 set es to es + vh * abs(ShTgEo[0] - ShTgEt[0]) / ah.
                if es < bj[j][0] set bj[j] to list(es, t1, tf).
            }
        }
        if mod(i, 6) = 0 ShDraw().
    }
    local b is list(1e9, 0, 0).
    for n in range(0, 3) {
        local m is 0.
        for j in range(1, 31) {
            if bj[j][0] < bj[m][0] set m to j.
        }
        if m > 0 {
            local c is ShTgRef(bj[m][1], bj[m][2], pp / 12, fx > 0).
            if c[0] < b[0] set b to c.
            set bj[m] to list(1e9, 0, 0).
        }
    }
    return b.
}

function ShTgSnap {
    parameter tg.
    wait 0.
    set ShTgT0 to time:seconds.
    set ShTgEo to ShTgEl(ship:position - body:position, ship:velocity:orbit).
    set ShTgEt to ShTgEl(tg:position - body:position, tg:velocity:orbit).
}

function ShTgPut {
    parameter tc, dv, no, ms.
    local st is ShTgAt(ShTgEo, tc).
    local sg is ShTgAt(ShTgEt, tc).
    local fr is ShTgFr(sg).
    local dr is st[0] - sg[0].
    local dw is st[1] - sg[1] - vcrs(vcrs(sg[0], sg[1]), dr) / sg[0]:sqrmagnitude.
    local fo is ShTgFr(st).
    set ShTgRl to list(mod(arctan2(vdot(dr, fo[2]), -vdot(dr, fo[0])) + 360, 360), vdot(dr, fr[0]) / 1000, vdot(dr, fr[1]) / 1000, vdot(dr, fr[2]) / 1000, vdot(dw, fr[0]), vdot(dw, fr[1]), vdot(dw, fr[2])).
    set ShTgNo to no.
    set ShTgMn to list(ShTgT0 + tc, vdot(dv, fo[0]), vdot(dv, fo[1]), vdot(dv, fo[2]), dv:mag, ms).
    ShLog("ORBIT TGT " + no + " in " + round(tc) + " dv " + round(dv:mag, 2) + " t2 " + round(ShTgT[1] - ShTgT0) + " miss " + round(ms)).
    set ShMsg to "".
    set ShMnvr to false.
    set ShGo to false.
    set ShLoaded to false.
    set ShNdLd to false.
    if dv:mag < 0.15 {
        set ShDv to list(0, 0, 0).
        set ShMsg to "MNVR NOT REQD".
        return.
    }
    set ShTig to ShTgT0 + tc - dv:mag * ship:mass / max(1, ShOmsGeo()[0]) / 2.
    local ax is ShTgFr(ShTgAt(ShTgEo, ShTig - ShTgT0)).
    set ShDv to list(round(vdot(dv, ax[0]), 2), round(vdot(dv, ax[1]), 2), round(vdot(dv, ax[2]), 2)).
    ShLoad().
    if ship:mass * (1 - constant:e ^ (-dv:mag / 316 / 9.80665)) > ShCgAmt(0) * ShDmLf set ShMsg to "OMS QTY LOW".
}

function ShTgOne {
    local ip is config:ipu.
    set config:ipu to max(ip, 2000).
    ShTgSol().
    set config:ipu to ip.
}

function ShTgSol {
    local tg is ShTgVs().
    if tg = 0 {
        set ShMsg to "NO TARGET".
        return.
    }
    set ShMsg to "COMPUTING".
    ShDraw().
    ShTgSnap(tg).
    local t1 is ShTgT[0] - ShTgT0.
    local t2 is ShTgT[1] - ShTgT0.
    local fx is choose t1 if ShTgFx and ShTgT[1] = 0 and t1 > 30 else 0.
    if t2 > 240 and ShTgNo <> 1 {
        local no is choose 2 if t1 > 30 else 3.
        if no = 3 set t1 to 120.
        local e is ShTgEv(t1, t2 - t1, false).
        if e[0] < 9e8 {
            set ShTgT[0] to ShTgT0 + t1.
            ShTgPut(t1, e[1], no, e[3]).
        } else set ShMsg to "NO SOLUTION".
        return.
    }
    local ri is vang(ShTgEo[6], ShTgEt[6]).
    if ri > ShTgInc and fx = 0 {
        local nd is vcrs(ShTgEo[6], ShTgEt[6]):normalized.
        local bt is 1e9.
        for k in list(-1, 1) {
            local sn is nd * k.
            local tn is ShTgAng(ShTgAt(ShTgEo, 0)[0], sn, ShTgEo[6]) / ShTgEo[4].
            for i in range(0, 4) {
                local an is ShTgAng(ShTgAt(ShTgEo, tn)[0], sn, ShTgEo[6]).
                set tn to tn + (choose an - 360 if an > 180 else an) / ShTgEo[4].
            }
            if tn < ShTgLead set tn to tn + 360 / ShTgEo[4].
            set bt to min(bt, tn).
        }
        local st is ShTgAt(ShTgEo, bt).
        local ir is st[0]:normalized.
        local hv is vxcl(ir, st[1]).
        set ShTgT to list(ShTgT0 + bt, 0).
        ShTgPut(bt, vcrs(ShTgEt[6], ir):normalized * hv:mag - hv, 1, 0).
        return.
    }
    local b is ShTgFind(fx).
    if b[0] > 9e8 {
        set ShMsg to "NO SOLUTION".
        return.
    }
    local e is ShTgEv(b[1], b[2], true).
    set ShTgFx to false.
    set ShTgT to list(ShTgT0 + b[1], ShTgT0 + b[1] + b[2]).
    ShTgPut(b[1], e[1], 2, e[3]).
}

function ShTgTwo {
    local tg is ShTgVs().
    if tg = 0 {
        set ShMsg to "NO TARGET".
        return.
    }
    ShTgSnap(tg).
    if ShTgT[1] < ShTgT0 + 60 set ShTgT[1] to ShTgT0 + 120.
    local tc is ShTgT[1] - ShTgT0.
    local st is ShTgAt(ShTgEo, tc).
    local sd is ShTgAim(tc).
    ShTgPut(tc, sd[1] - st[1], 4, (sd[0] - st[0]):mag).
}

function ShTgItem {
    parameter n, vals.
    if ShMM < 201 or ShMM > 202 or ShBurn {
        set ShMsg to "OPS 201 REQD".
        return.
    }
    local k is vals:length.
    if n = 1 and k = 1 and vals[0] = 1 {
        set ShTgT to list(0, 0).
        set ShTgNo to 0.
        set ShTgFx to false.
        set ShTgMn to list(0, 0, 0, 0, 0, 0).
        set ShTgRl to list(0, 0, 0, 0, 0, 0, 0).
    } else if (n = 2 or n = 13) and k = 4 {
        local tt is ShT0 + abs(vals[0]) * 86400 + abs(vals[1]) * 3600 + abs(vals[2]) * 60 + abs(vals[3]).
        if n = 2 {
            set ShTgT to list(tt, 0).
            set ShTgFx to true.
        } else set ShTgT[1] to tt.
        set ShTgNo to 0.
    } else if n = 17 and k = 1 and vals[0] > 0 and ShTgT[0] > 0 {
        set ShTgT[1] to ShTgT[0] + vals[0] * 60.
        set ShTgNo to 0.
    } else if n >= 18 and n + k <= 21 and k > 0 {
        for i in range(0, k) set ShTgOf[n - 18 + i] to ShLim(vals[i], -999, 999).
    } else if n = 25 and k = 0 and ShTgT[1] > 0 {
        set ShTgT to list(ShTgT[1], 0).
        set ShTgFx to true.
        set ShTgNo to 0.
    } else if n = 28 and k = 0 ShTgOne().
    else if n = 29 and k = 0 ShTgTwo().
    else ShErr().
}

function ShTgNode {
    if not hasnode {
        set ShMsg to "NO NODE".
        return.
    }
    local nd is nextnode.
    local dv is nd:deltav.
    set ShTig to time:seconds + nd:eta - dv:mag * ship:mass / max(1, ShOmsGeo()[0]) / 2.
    local ax is ShLvlh(ShTig).
    set ShDv to list(round(vdot(dv, ax[0]), 2), round(vdot(dv, ax[1]), 2), round(vdot(dv, ax[2]), 2)).
    set ShMnvr to false.
    ShLoad().
    set ShNdLd to ShLoaded.
    ShLog("NODE dv " + round(dv:mag, 2) + " in " + round(ShTig - time:seconds)).
}

function ShTgTm {
    parameter tt.
    return choose ShClock(tt - ShT0) if tt > 0 else "000/00:00:00".
}

function ShDrawTgt {
    ShSpHead("034", "ORBIT TGT").
    local m is ShTgMn.
    ShSet(3, "  MNVR      TIG         ΔVX    ΔVY    ΔVZ     ΔVT").
    ShSet(4, "  " + ShPadL(ShTgNo, 2) + (choose "*" if m[0] > 0 and m[0] < time:seconds else " ") + " " + ShTgTm(m[0]) + "  " + ShSgn(m[1], 5, 1) + " " + ShSgn(m[2], 5, 1) + " " + ShSgn(m[3], 5, 1) + "  " + ShSgn(m[4], 5, 1)).
    ShSet(5, ShPut("", 27, "PRED MATCH= " + ShPadL(round(m[5]), 7))).
    ShSet(7, ShPut("  INPUTS", 37, "CONTROLS")).
    ShSet(8, ShPut("  1 TGT NO             " + ShPadL(ShTgNo, 2), 37, "T2 TO T1   25")).
    ShSet(9, "  2 T1 TIG   " + ShTgTm(ShTgT[0])).
    ShSet(10, ShPut("  6   EL         " + ShPadL(ShFix(ShTgRl[0], 2), 8), 37, "COMPUTE T1 28")).
    ShSet(11, ShPut("  7   ΔX/DNRNG  " + ShSgn(ShTgRl[1], 7, 2), 37, "COMPUTE T2 29")).
    ShSet(12, "  8   ΔY        " + ShSgn(ShTgRl[2], 7, 2)).
    ShSet(13, "  9   ΔZ/ΔH     " + ShSgn(ShTgRl[3], 7, 2)).
    ShSet(14, " 10   ΔXDOT     " + ShSgn(ShTgRl[4], 7, 2)).
    ShSet(15, " 11   ΔYDOT     " + ShSgn(ShTgRl[5], 7, 2)).
    ShSet(16, " 12   ΔZDOT     " + ShSgn(ShTgRl[6], 7, 2)).
    local zz is latlng(90, 0):position - body:position.
    set zz to zz:normalized.
    local xx is vxcl(zz, solarprimevector):normalized.
    local yy is vcrs(xx, zz):normalized.
    local rv is (ship:position - body:position) / 1000.
    local vv is ship:velocity:orbit / 1000.
    ShSet(17, ShPut(" 13 T2 TIG   " + ShTgTm(ShTgT[1]), 36, "ORBITER STATE")).
    ShSet(18, ShPut(" 17   ΔT        " + ShSgn(choose (ShTgT[1] - ShTgT[0]) / 60 if ShTgT[1] > 0 else 0, 7, 1), 36, ShClock(time:seconds - ShT0))).
    ShSet(19, ShPut(" 18   ΔX        " + ShSgn(ShTgOf[0], 7, 2), 36, " X " + ShSgn(vdot(rv, xx), 9, 3))).
    ShSet(20, ShPut(" 19   ΔY        " + ShSgn(ShTgOf[1], 7, 2), 36, " Y " + ShSgn(vdot(rv, yy), 9, 3))).
    ShSet(21, ShPut(" 20   ΔZ        " + ShSgn(ShTgOf[2], 7, 2), 36, " Z " + ShSgn(vdot(rv, zz), 9, 3))).
    ShSet(22, ShPut("", 36, "VX " + ShSgn(vdot(vv, xx), 9, 6))).
    ShSet(23, ShPut("", 36, "VY " + ShSgn(vdot(vv, yy), 9, 6))).
    ShSet(24, ShPut("", 36, "VZ " + ShSgn(vdot(vv, zz), 9, 6))).
}
