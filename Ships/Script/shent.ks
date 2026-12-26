@lazyglobal off.

global ShEnTab is list(
    list(7753778, 1224393, 80000, -183.38, 23.045, 5241, 580759, 36794, 0.21114),
    list(7752673, 1167587, 77085, -180.84, 23.166, 4799.2, 579637, 33105, 0.2219),
    list(7748623, 1110589, 74215, -177.89, 23.305, 4380.6, 577577, 29620, 0.26096),
    list(7740798, 1053416, 71395, -174.51, 23.307, 3943.3, 572702, 26342, 0.33603),
    list(7726543, 996093, 68634, -170.62, 23.12, 3533.8, 568060, 23276, 0.46355),
    list(7701839, 938660, 65939, -166.09, 22.721, 3113.2, 559473, 20424, 0.67787),
    list(7660688, 881177, 63323, -160.74, 21.858, 2729.3, 547983, 17786, 1.0161),
    list(7597386, 825527, 60878, -154.6, 20.776, 2374.1, 531558, 15434, 1.4976),
    list(7497727, 768249, 58463, -147.08, 19.425, 2033.2, 508789, 13215, 2.2001),
    list(7351779, 711316, 56178, -138.3, 17.868, 1741.7, 481590, 11204, 3.1421),
    list(7149185, 654959, 54043, -128.43, 15.97, 1457.4, 448494, 9384.5, 4.306),
    list(6884222, 599454, 52072, -117.94, 14.309, 1224, 410254, 7775.7, 5.5942),
    list(6557192, 545101, 50268, -107.62, 12.457, 1039.9, 369863, 6356.6, 7.001),
    list(6174154, 492207, 48621, -98.582, 10.925, 857.71, 328722, 5118.2, 8.3939),
    list(5746322, 441065, 47100, -92.028, 9.5294, 719.25, 286300, 4050.5, 9.7595),
    list(5287605, 391932, 45657, -89.059, 8.0756, 598.17, 247277, 3135, 10.975),
    list(4811742, 345026, 44227, -90.459, 7.0312, 513.46, 208797, 2375.7, 12.118),
    list(4323753, 300538, 42739, -96.164, 6.0969, 416.65, 174807, 1751.8, 13.418),
    list(3825126, 258677, 41131, -105.34, 5.4749, 352.88, 143502, 1249.9, 14.682),
    list(3321467, 219664, 39355, -116.95, 4.9392, 273.09, 115049, 852.64, 16.018),
    list(2828644, 184824, 37453, -128.33, 4.42, 225.64, 88138, 562.88, 17.361),
    list(2322019, 152203, 35317, -138.1, 4.0993, 183.68, 62058, 343.35, 18.757),
    list(1832150, 123294, 33055, -144.04, 3.6929, 125.01, 39584, 190.88, 19.858),
    list(1383493, 98364, 30729, -145.63, 3.4485, 99.746, 20766, 92.198, 20.731),
    list(997473, 77597, 28441, -139.75, 3.1956, 59.415, 6725.5, 34.695, 20.194),
    list(714039, 60858, 26248, -136.36, 2.37, 2.439, 167.48, 7.1863, 16.237)
).
global ShEnLat is 29.06735.
global ShEnLng is -81.03944.
global ShEnM is list(0.5, 0.8, 1.3, 2.6, 3.4, 4.5, 14).
global ShEnA is list(18, 18, 18, 18, 27, 29, 31).
global ShEnEn is 1e7.
global ShEnQs is 0.8.
global ShEnCr is 70000.
global ShEnSu is 3.
global ShEnDay is true.
global ShEnWt is 1.5.
global ShEnGain is 3.
global ShEnKa is 20.
global ShEnRef is 0.719.
global ShEnCbm is 0.342.
global ShEnNrm is 90.
global ShEnDvR is 26900.
global ShEnTrm is 0.
global ShEnSgn is 0.
global ShEnAl is 38.
global ShEnBk is 0.
global ShEnNext is 0.
global ShEnTm is 0.
global ShEnCmdA is 38.
global ShEnCmdB is 0.
global ShEnS is 0.
global ShEnAz is 0.
global ShEnD is 0.
global ShEnDr is 0.
global ShEnVr is 0.
global ShEnVp is 0.
global ShEnVt is 0.
global ShEnRb is 0.
global ShEnSp is 0.
global ShEnLogT is 0.
global ShEnDotT is 0.
global ShEnDot is list(list(0, 0), list(0, 0), list(0, 0)).
global ShEnWin is list(list(3800, 3000, 172.28, 1325.65), list(3000, 2200, 103.7, 424.88), list(2200, 1600, 73.93, 206.48), list(1600, 1150, 57.59, 120.57), list(1150, 800, 46.86, 79.81)).

function ShEcef {
    parameter la, lo.
    return V(cos(la) * cos(lo), cos(la) * sin(lo), sin(la)).
}

function ShX {
    parameter a, b.
    return V(a:y * b:z - a:z * b:y, a:z * b:x - a:x * b:z, a:x * b:y - a:y * b:x).
}

function ShLim {
    parameter x, a, b.
    return max(a, min(b, x)).
}

function ShEnRow {
    parameter en.
    local i is 0.
    until i > ShEnTab:length - 3 or ShEnTab[i + 1][0] < en {
        set i to i + 1.
    }
    local a is ShEnTab[i].
    local b is ShEnTab[i + 1].
    local k is ShLim((en - a[0]) / (b[0] - a[0]), 0, 1).
    local o is list().
    for j in range(0, 9) {
        o:add(a[j] + (b[j] - a[j]) * k).
    }
    return o.
}

function ShEnArr {
    parameter t0, nrm.
    local mu is body:mu.
    local r0 is positionat(ship, t0) - body:position.
    local v0 is velocityat(ship, t0):orbit.
    local nn is vcrs(v0, r0):normalized.
    local rm is r0:mag.
    local ra is body:radius + 80000.
    local qe is 1 / ra - ShEnTab[0][3] ^ 2 / 2 / mu.
    local rp is body:radius + ShLim((qe * rm - 1) / (rm / ra ^ 2 - qe) - body:radius, 0, 60000).
    local hv is vxcl(r0, v0).
    local ht is sqrt(2 * mu * rm * rp / (rm + rp)) / rm.
    local pro is ht - hv:mag.
    local o is ShEnFly(t0, r0, v0 + hv:normalized * pro + nn * nrm).
    set o[3] to pro.
    return o.
}

function ShEnFly {
    parameter t0, r0, v1.
    local mu is body:mu.
    local rm is r0:mag.
    local r1 is body:radius + 80000.
    local ev is r0 * (v1:sqrmagnitude / mu - 1 / rm) - v1 * (vdot(r0, v1) / mu).
    local ec is ev:mag.
    local h is vcrs(v1, r0):mag.
    local nu1 is 360 - arccos(ShLim((h * h / mu / r1 - 1) / ec, -1, 1)).
    local nu0 is arccos(ShLim(vdot(ev, r0) / ec / rm, -1, 1)).
    if vdot(r0, v1) < 0 set nu0 to 360 - nu0.
    local k is sqrt((1 - ec) / (1 + ec)).
    local e0 is 2 * arctan2(k * sin(nu0 / 2), cos(nu0 / 2)).
    local e1 is 2 * arctan2(k * sin(nu1 / 2), cos(nu1 / 2)).
    local ma is e1 - e0 - ec * constant:radtodeg * (sin(e1) - sin(e0)).
    if ma < 0 set ma to ma + 360.
    local sma is 1 / (2 / rm - v1:sqrmagnitude / mu).
    local t1 is t0 + ma * constant:degtorad * sqrt(sma ^ 3 / mu).
    local dn is nu1 - nu0.
    local tv is vxcl(r0, v1):normalized.
    local ga is body:geopositionof((r0:normalized * cos(dn) + tv * sin(dn)) * r1 + body:position).
    local gb is body:geopositionof((r0:normalized * cos(dn + 1) + tv * sin(dn + 1)) * r1 + body:position).
    local rot is 360 * (t1 - time:seconds) / body:rotationperiod.
    local pa is ShEcef(ga:lat, ga:lng - rot).
    local pb is ShEcef(gb:lat, gb:lng - rot).
    local dd is vxcl(pa, pb):normalized * (h / r1).
    local wr is ShX(V(0, 0, 1), pa) * (constant:degtorad * 360 / body:rotationperiod * r1).
    local tg is ShEcef(ShEnLat, ShEnLng).
    local off is -body:radius * constant:degtorad * arcsin(ShLim(vdot(ShX(pa, dd - wr):normalized, tg), -1, 1)).
    return list(t1, vang(pa, tg) * constant:degtorad * body:radius, off - ShEnTab[0][7], 0, gb:lat - ga:lat, vdot(dd, tg - pa), ga:lat).
}

function ShSunVec {
    return body("Sun"):position - body:position.
}

function ShEnSun {
    parameter t1.
    local dl is 360 * (t1 - time:seconds) / body:rotationperiod.
    return 90 - vang(latlng(ShEnLat, ShEnLng + dl):position - body:position, ShSunVec()).
}

function ShEnSolve {
    parameter tick.
    local per is ship:orbit:period.
    local s0 is ShEnTab[0][1].
    local inc is ship:orbit:inclination.
    local rate is body:radius * constant:degtorad * (360 / per - 360 / body:rotationperiod * cos(inc)).
    local ua is arcsin(ShLim(sin(ShEnLat) / sin(inc), -1, 1)).
    local tb is time:seconds + 400.
    local brs is list().
    for ut in list(180 - ua, ua) {
        local u0 is ut - s0 / body:radius * constant:radtodeg.
        local lt0 is arcsin(sin(inc) * sin(u0)).
        local sg is choose 1 if cos(u0) > 0 else -1.
        if brs:length = 0 or ua < 80 brs:add(list(lt0, sg, 1e9, 0)).
    }
    for i in range(0, 60) {
        local a is ShEnArr(tb + per * i / 60, 0).
        for b in brs {
            if a[4] * b[1] > 0 and abs(a[6] - b[0]) < b[2] {
                set b[2] to abs(a[6] - b[0]).
                set b[3] to tb + per * i / 60.
            }
        }
        tick().
    }
    local nt is list(0, 0, 0, 1e9, 0, 0, 0).
    local rev is 0.
    until rev > 100 {
        local day is list(0, 0, 0, 1e9, 0, 0, 0).
        for b in brs {
            local tc is b[3] + per * rev.
            local a is ShEnArr(tc, 0).
            if a[5] > 0 and abs(a[2]) < 200000 and abs(a[1] - s0) < 300000 {
                local nrm is 0.
                for i in range(0, 6) {
                    set tc to tc + (a[1] - s0) / rate.
                    if i > 0 {
                        local z is ShEnArr(tc, nrm).
                        local w is ShEnArr(tc, nrm + 10).
                        if abs(w[2] - z[2]) > 1 set nrm to ShLim(nrm - 10 * z[2] / (w[2] - z[2]), -ShEnNrm, ShEnNrm).
                    }
                    set a to ShEnArr(tc, nrm).
                    tick().
                }
                if tc > time:seconds + 240 and abs(a[1] - s0) < 5000 and abs(a[2]) < ShEnCr {
                    local su is ShEnSun(a[0] + 700).
                    local c is list(tc, a[3], nrm, abs(a[2]), a[2], a[0], su).
                    if (su > ShEnSu or not ShEnDay) and c[3] < day[3] set day to c.
                    if nt[3] > 1e8 set nt to c.
                }
            }
        }
        if day[3] < 1e8 return day.
        if nt[3] < 1e8 and per * rev > ShEnWt * 86400 return nt.
        tick().
        set rev to rev + 1.
    }
    return nt.
}

function ShEnTrim {
    parameter vgo.
    local r0 is -body:position.
    local v0 is ship:velocity:orbit.
    local bw is -vxcl(r0, v0):normalized.
    local a is ShEnFly(time:seconds, r0, v0).
    local need is (ShEnTab[0][1] - a[1]) / ShEnDvR.
    local had is vdot(vgo, bw).
    set ShEnTrm to need - had.
    if abs(ShEnTrm) > 6 return vgo.
    return vgo + bw * ShEnTrm.
}

function ShEnInit {
    set ShEnSgn to 0.
    set ShEnAl to 32.
    set ShEnBk to 0.
    set ShEnNext to 0.
    set ShEnTm to time:seconds.
    set ShEnVt to 0.
    set ShEnCmdA to 32.
    set ShEnCmdB to 0.
    if exists("0:/shentry.log") deletepath("0:/shentry.log").
}

function ShEnGuide {
    local vs is ship:velocity:surface.
    local vm is max(1, vs:mag).
    local rr is body:radius + altitude.
    local en is vm ^ 2 / 2 - body:mu / rr + body:mu / body:radius.
    set ShEnEn to en.
    local c is ShEnRow(en).
    local uu is up:vector.
    local nv is north:vector.
    local ev is heading(90, 0):vector.
    local vv is vdot(vs, uu).
    local tg is latlng(ShEnLat, ShEnLng).
    local s is vang(tg:position - body:position, uu) * constant:degtorad * body:radius.
    local hv is vxcl(uu, vs):normalized.
    local rt is ev * vdot(hv, nv) - nv * vdot(hv, ev).
    local off is body:radius * constant:degtorad * arcsin(ShLim(vdot((tg:position - body:position):normalized, rt), -1, 1)) - c[7].
    local th is vxcl(uu, tg:position):normalized.
    set ShEnAz to arctan2(vdot(th, rt), vdot(th, hv)).
    local sp is c[1] + c[4] * (altitude - c[2]) + c[5] * (vv - c[3]).
    set ShEnSp to sp.
    local cb is ShEnRef + ShEnGain * (s - sp) / max(8000, c[6]).
    local da is 0.
    if cb > 1 set da to ShLim((1 - cb) * ShEnKa, -6, 0).
    else if cb < ShEnCbm set da to ShLim((ShEnCbm - cb) * ShEnKa, 0, 2).
    local bk is arccos(ShLim(cb, ShEnCbm, 1)).
    local db is 1500 + 4500 * ShLim(en / 6000000, 0, 1).
    if ShEnSgn = 0 set ShEnSgn to choose 1 if off > 0 else -1.
    else if off * ShEnSgn < -db {
        set ShEnSgn to -ShEnSgn.
        ShEnLog("REVERSAL " + round(off)).
    }
    local ma is 14.
    if altitude < 79000 {
        local pk is ship:q.
        local rho is 2 * pk * constant:atmtokpa * 1000 / vm ^ 2.
        if rho > 0 set ma to vm / sqrt(1.4 * body:atm:altitudepressure(altitude) * constant:atmtokpa * 1000 / rho).
    }
    set ma to ShLim(ma, 0, 14).
    local i is 0.
    until i > ShEnM:length - 3 or ShEnM[i + 1] > ma {
        set i to i + 1.
    }
    local al is ShEnA[i] + (ShEnA[i + 1] - ShEnA[i]) * ShLim((ma - ShEnM[i]) / (ShEnM[i + 1] - ShEnM[i]), 0, 1).
    set ShTaMa to ma.
    if ShTaOn ShTaGain(ShTaIp(ShTaL, ma)).
    set ShEnCmdA to al + da * ShLim(ma - 3, 0, 1).
    set ShEnCmdB to bk * ShEnSgn.
    set ShEnS to s.
    set ShEnDr to c[8].
    set ShEnVr to c[3].
    set ShEnRb to arccos(ShEnRef).
    if ShEnVt > 0 and time:seconds > ShEnVt {
        set ShEnD to ShEnD + ((ShEnVp - vm) / (time:seconds - ShEnVt) - body:mu / rr ^ 2 * vv / vm - ShEnD) * 0.5.
    }
    set ShEnVt to time:seconds.
    set ShEnVp to vm.
    if time:seconds > ShEnLogT {
        set ShEnLogT to time:seconds + 2.
        local f is ship:facing:forevector.
        local lf is ship:facing:topvector.
        local vh is vs:normalized.
        local n is (uu - vh * vdot(uu, vh)):normalized.
        ShEnLog("alt " + round(altitude) + " v " + round(vm, 1) + " vv " + round(vv, 1) + " m " + round(ma, 2) + " q " + round(ship:q * constant:atmtokpa, 2) +
            " s " + round(s) + " sp " + round(sp) + " off " + round(off) + " cb " + round(cb, 3) + " aC " + round(ShEnCmdA, 1) + " a " + round(vang(f, vh) * (choose 1 if vdot(f, lf - vh * vdot(lf, vh)) > 0 else -1), 1) +
            " bC " + round(ShEnCmdB, 1) + " b " + round(arctan2(vdot(lf, rt), vdot(lf, n)), 1) + " D " + round(ShEnD, 2) + " Dr " + round(ShEnDr, 2) + " u " + round(ShTaU[0], 2) + " " + round(ShTaU[1], 2) + " " + round(ShTaU[2], 2) + " be " + round(ShTaSt4[1], 1) + " m " + round(ship:mass, 2)).
    }
}

function ShEnLog {
    parameter t.
    log "T+" + round(time:seconds - ShT0, 1) + " " + t to "0:/shentry.log".
}

function ShEnSteer {
    local dt is ShLim(time:seconds - ShEnTm, 0, 1).
    set ShEnTm to time:seconds.
    set ShEnAl to ShEnAl + ShLim(ShEnCmdA - ShEnAl, -3 * dt, 3 * dt).
    set ShEnBk to ShEnBk + ShLim(ShEnCmdB - ShEnBk, -8 * dt, 8 * dt).
    local vh is ship:velocity:surface:normalized.
    local uu is up:vector.
    local n is (uu - vh * vdot(uu, vh)):normalized.
    local hv is vxcl(uu, vh):normalized.
    local ev is heading(90, 0):vector.
    local nv is north:vector.
    local rt is ev * vdot(hv, nv) - nv * vdot(hv, ev).
    local lf is n * cos(ShEnBk) + rt * sin(ShEnBk).
    return lookdirup(vh * cos(ShEnAl) + lf * sin(ShEnAl), lf * cos(ShEnAl) - vh * sin(ShEnAl)).
}

function ShEnPlan {
    set ShMsg to "COMPUTING".
    local b is ShEnSolve({ ShDraw(). }).
    set ShMsg to "".
    if b[3] > 1e8 {
        set ShMsg to "NO DEORB OPP".
        return.
    }
    local r0 is positionat(ship, b[0]) - body:position.
    local v0 is velocityat(ship, b[0]):orbit.
    local dv is vxcl(r0, v0):normalized * b[1] + vcrs(v0, r0):normalized * b[2].
    local ge is ShOmsGeo().
    set ShTig to b[0] - dv:mag * ship:mass / max(1, ge[0]) / 2.
    local ax is ShLvlh(ShTig).
    set ShDv to list(round(vdot(dv, ax[0]), 1), round(vdot(dv, ax[1]), 1), round(vdot(dv, ax[2]), 1)).
    set ShMnvr to false.
    set ShGo to false.
    ShLoad().
    if b[6] < ShEnSu set ShMsg to "NIGHT LDG".
    ShLog("DEORB dv " + round(dv:mag, 1) + " nrm " + round(b[2], 1) + " off " + round(b[4]) + " in " + round(ShTig - time:seconds) + " ei " + round(b[5] - time:seconds) + " sun " + round(b[6])).
}

function ShPhEnt {
    if ShEnTm = 0 {
        ShEnInit().
        sas off.
        rcs on.
        set steeringmanager:rollcontrolanglerange to 20.
        set ShSteer to ShEnSteer().
        lock steering to ShSteer.
    }
    if time:seconds >= ShEnNext {
        set ShEnNext to time:seconds + 1.
        ShEnGuide().
        if altitude > 80000 {
            set ShEnCmdB to 0.
            set ShEnCmdA to 32.
            set ShEnSgn to 0.
        }
    }
    set ShSteer to ShEnSteer().
    if not ShTaOn and ship:q * constant:atmtokpa > ShEnQs {
        unlock steering.
        rcs off.
        ShFcs(true, true, true).
        set ShTaPh to 0.
        ShTaGain(ShTaIp(ShTaL, ShTaMa)).
        ShTaArm().
        ShEnLog("AERO q " + round(ship:q * constant:atmtokpa, 2)).
    }
    if ShTaOn {
        if ShCsP set ShEnAl to ShTaAc.
        else set ShTaAc to ShEnAl.
        if ShCsR set ShEnBk to ShTaBc.
        else set ShTaBc to ShEnBk.
    }
    if ShEnEn < ShTaEn or altitude < 15000 {
        set steeringmanager:rollcontrolanglerange to 5.
        set ShEnTm to 0.
        set ShTaPh to 0.
        set ShMM to 305.
        ShEnLog("TAEM s " + round(ShEnS) + " alt " + round(altitude) + " v " + round(ship:velocity:surface:mag)).
    }
}

function ShEnRow2 {
    parameter x.
    return 22.9 - ShLim(x, 0, 50) / 50 * 19.3.
}

function ShEnPage {
    local sv is ship:velocity:surface:mag.
    return choose 1 if sv > 3000 else choose 2 if sv > 2200 else choose 3 if sv > 1600 else choose 4 if sv > 1150 else 5.
}

function ShDrawEnt {
    local pg is ShEnPage().
    local a is ShPut(ShPut(ShPut("", 2, ShMM + "1/"), 18, "ENTRY TRAJ " + pg), 36, "1").
    ShSet(1, ShPut(a, 39, ShClock(time:seconds - ShT0))).
    local rs is ShPut("", 39, ShClock(0)).
    ShSet(2, ShPut(rs, 2, "α   D")).
    local vm is ship:velocity:surface:mag.
    local sd is choose "L" if ShEnCmdB < 0 else "R".
    ShSet(4, "           1 BIAS +00").
    ShSet(5, "           D REF " + ShPadL(ShFix(ShEnDr, 1), 4)).
    ShSet(6, "           q    " + ShPadL(ShFix(ship:q * constant:atmtokpa, 1), 5)).
    ShSet(7, "           ΔAZ  " + ShSgn(ShEnAz, 4, 1)).
    ShSet(8, "           RNG  " + ShPadL(round(ShEnS / 1000), 5)).
    ShSet(9, choose "           LO ENRGY" if ShEnSp > 0 and ShEnS > ShEnSp + 25000 else "").
    ShSet(10, "           3 INH").
    ShSet(15, ShPut("", 39, "NY      " + ShSgn(ShSpG:x, 4, 2))).
    ShSet(16, ShPut("", 39, "NY TRIM + .00")).
    ShSet(17, ShPut("", 39, "AIL     " + ShSgn(choose 35 * ShTaU[1] if ShTaOn else 0, 4, 1))).
    ShSet(18, ShPut("", 39, "RUD     " + ShSgn(choose 35 * ShTaU[2] if ShTaOn else 0, 4, 1))).
    ShSet(19, ShPut("", 38, "ZERO H BIAS 2")).
    ShSet(20, ShPut("", 39, "H BIAS  +  0")).
    ShSet(21, ShPut("", 42, "REF  " + ShSgn(ShEnVr, 3, 0))).
    ShSet(22, ShPut("", 37, "ROLL REF " + ShPadL(sd + round(ShEnRb), 4))).
    ShSet(23, ShPut("", 42, "CMD " + ShPadL(sd + round(abs(ShEnCmdB)), 4))).
    local w is ShEnWin[pg - 1].
    local x is 23 + (ShEnS / 1000 - w[2]) / (w[3] - w[2]) * 25.
    local y is 3.5 + (w[0] - vm) / (w[0] - w[1]) * 20.
    ShMove("sh", x > 22 and x < 50 and y > 2.5 and y < 24, x, y).
    local al is vang(ship:facing:forevector, ship:velocity:surface).
    ShMove("ra", true, 1.6, ShEnRow2(al)).
    ShMove("ca", true, 0.1, ShEnRow2(ShEnAl)).
    ShMove("l1", true, 8.4, ShEnRow2(ShEnD)).
    ShMove("cd", true, 9.9, ShEnRow2(ShEnDr)).
    ShMove("vi", true, 18 + ShLim(ShEnAz, -20, 20) / 20 * 9, 2).
    if time:seconds > ShEnDotT {
        set ShEnDotT to time:seconds + 15.
        set ShEnDot to list(ShEnDot[1], ShEnDot[2], list(ShEnS, vm)).
    }
    for i in range(0, 3) {
        local dq is ShEnDot[i].
        local dx is 23 + (dq[0] / 1000 - w[2]) / (w[3] - w[2]) * 25.
        local dy is 3.5 + (w[0] - dq[1]) / (w[0] - w[1]) * 20.
        ShMove("d" + i, dq[1] > 0 and dx > 22 and dx < 50 and dy > 2.5 and dy < 24, dx, dy).
    }
}
