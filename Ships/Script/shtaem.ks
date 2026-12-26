@lazyglobal off.

global ShTaTab is list(list(17497, 8679, 164), list(21359, 10698, 227), list(25221, 13704, 261), list(29083, 16244, 295), list(32945, 17926, 390), list(36807, 19237, 487), list(40669, 20399, 566), list(44531, 21474, 630), list(48393, 22474, 687), list(52255, 23405, 738), list(56117, 24264, 785)).
global ShTaGs is 0.4877.
global ShTaXa is 300.
global ShTaEn is 540000.
global ShTaPt is list(latlng(28.72532, -80.812163), latlng(28.613748, -80.738615), latlng(28.66025, -80.94016)).
global ShTaM is list(0.2, 0.4, 0.6, 0.8, 0.95, 1.1, 1.4, 2, 3, 5, 8, 12).
global ShTaL is list(16.2, 9.7, 6.3, 3.8, 2.9, 2.7, 2.6, 2.3, 1.8, 1.4, 1.4, 1.3).
global ShTaMp is list(912, 543, 353, 211, 158, 148, 140, 121, 97, 79, 79, 75).
global ShTaMr is list(1645, 978, 635, 384, 293, 277, 260, 227, 185, 147, 145, 132).
global ShTaMy is list(174, 103, 67, 41, 31, 30, 28, 24, 18, 13, 13, 12).
global ShTaMa0 is list(0.11, 0.11, 0.10, 0.16, 0.22, 0.27, 0.26, 0.28, 0.24, 0.1, 0, 0).
global ShTaTr is list(0.03, 0.028, 0.028, 0.029, 0.029, 0.03, 0.029, 0.029, 0.024, 0.017, 0.014, 0.01).
global ShTaKk is list(1, 1, 1, 0, 0, 0).
global ShTaSt4 is list(0, 0, 0).
global ShTaAx is list(13, 13, 13, 13, 14, 15, 16, 18, 20, 20, 20, 20).
global ShTaI is list(1150, 230, 1250).
global ShTaPh is 0.
global ShTaFa is 4.5.
global ShTaXf is 6000.
global ShTaRh is 3000.
global ShTaSg is 0.
global ShTaEl is 0.
global ShTaH is 0.
global ShTaR is 0.
global ShTaX is 0.
global ShTaY is 0.
global ShTaHr is 0.
global ShTaEe is 0.
global ShTaPs is 0.
global ShTaAz is 0.
global ShTaSb is 0.
global ShTaSc is 0.
global ShTaSt is 0.
global ShTaAi is 0.
global ShTaAc is 28.
global ShTaBc is 0.
global ShTaT is 0.
global ShTaTd is 0.
global ShTaTs is 0.
global ShTaLg is 0.
global ShTaOn is false.
global ShTaBm is 45.
global ShTaHt is 99.
global ShTaRr is 0.
global ShTaWb is 0.
global ShTaWp is ShTaPt[1].
global ShTaRm is 5.
global ShTaRx is 1.
global ShTaPn is -0.1.
global ShTaT0 is 0.
global ShTaTl is 0.
global ShTaDt is 0.
global ShTaFv is V(0, 0, 0).
global ShTaTv is V(0, 0, 0).
global ShTaRt is list(0, 0, 0).
global ShTaIn is list(0, 0, 0).
global ShTaV is 0.
global ShTaD is 0.
global ShTaMa is 2.
global ShTaU is list(0, 0, 0).
global ShTaBk is list().
global ShTaHm is list().
global ShTaGa is 0.
global ShTaGb is 0.
global ShTaGf is -90.

function ShTaIp {
    parameter tb, x.
    local i is 0.
    until i > ShTaM:length - 3 or ShTaM[i + 1] > x {
        set i to i + 1.
    }
    return tb[i] + (tb[i + 1] - tb[i]) * ShLim((x - ShTaM[i]) / (ShTaM[i + 1] - ShTaM[i]), 0, 1).
}

function ShTaWr {
    parameter a.
    return mod(mod(a, 360) + 540, 360) - 180.
}

function ShFcs {
    parameter pt, rl, yw.
    for nm in list("benjee10.shuttle.elevon1", "benjee10.shuttle.elevon2", "benjee10.shuttle.bodyFlap", "benjee10.shuttle.rudder") {
        for p in ship:partsnamed(nm) {
            local ru is nm = "benjee10.shuttle.rudder".
            local el is not ru and nm <> "benjee10.shuttle.bodyFlap".
            local i is 0.
            until i >= p:modules:length {
                local md is p:getmodulebyindex(i).
                if md:name = "ModuleControlSurface" and md:hasfield("pitch") {
                    md:setfield("pitch", not (pt and not ru)).
                    md:setfield("roll", not (rl and el)).
                    md:setfield("yaw", not (yw and ru)).
                }
                set i to i + 1.
            }
        }
    }
}

function ShBrkInit {
    set ShTaBk to list().
    for p in ship:partsnamed("benjee10.shuttle.rudder") {
        local i is 0.
        until i >= p:modules:length {
            local md is p:getmodulebyindex(i).
            if md:name = "ModuleControlSurface" and md:hasfield("deploy angle") {
                ShTaBk:add(list(md, choose -1 if mod(ShTaBk:length, 2) = 0 else 1)).
                md:setfield("deploy angle", 0).
                md:setfield("deploy", true).
            }
            set i to i + 1.
        }
    }
}

function ShBrk {
    parameter x.
    if abs(x - ShTaSb) < 0.03 and x > 0 and x < 1 return.
    set ShTaSb to x.
    for b in ShTaBk b[0]:setfield("deploy angle", ShTaBm * x * b[1]).
}

function ShTaHud {
    local nm is choose "S-TRN" if ShTaSt <> 0 else list("", "ACQ", "HDG", "PRFNL", "FLARE", "ROLLOUT", "")[ShTaPh].
    for md in ShTaHm md:setfield("hud", (choose 0 if ShTaPh = 6 else ShTaPh) + ";" + nm + ";" + round(ShTaGa, 2) + ";" + round(ShTaGb, 2) + ";" + round(ShTaGf, 2) + ";" + round(ShTaSc, 2) + ";" + round(ShTaSb, 2) + ";" + round(ShTaEl, 2)).
}

function ShTaRef {
    parameter rg.
    if rg <= ShTaTab[0][0] {
        local h is max(0, ShTaGs * (rg + ShTaXa)).
        return list(h, sqrt(2 * 5000 / 1.2) * constant:e ^ (min(h, 12000) / 17000), ShTaGs).
    }
    local i is 0.
    until i > ShTaTab:length - 3 or ShTaTab[i + 1][0] > rg {
        set i to i + 1.
    }
    local a is ShTaTab[i].
    local b is ShTaTab[i + 1].
    local k is (rg - a[0]) / (b[0] - a[0]).
    return list(a[1] + (b[1] - a[1]) * k, a[2] + (b[2] - a[2]) * k, (b[1] - a[1]) / (b[0] - a[0])).
}

function ShTaInit {
    unlock steering.
    ShFcs(true, true, true).
    ShBrkInit().
    set ShTaHm to list().
    for p in ship:partsnamedpattern("^benjee10.shuttle.forwardFuselage") {
        if p:hasmodule("ModuleShuttleHud") ShTaHm:add(p:getmodule("ModuleShuttleHud")).
    }
    set ShTaPh to 1.
    set ShTaR to 50000.
    set ShTaXf to 6000.
    set ShTaSg to 0.
    set ShTaSt to 0.
    set ShTaAi to 0.
    set ShTaAc to ShLim(ShEnAl, 5, 35).
    set ShTaBc to ShEnBk.
    set ShTaT to 0.
    set ShTaTs to 0.
    set ShTaV to 0.
    set ShTaD to ShEnD.
    set ShMsg to "".
    set ShTaT0 to time:seconds.
    if exists("0:/shtaem.log") deletepath("0:/shtaem.log").
    ShTaGuide().
    ShTaArm().
}

function ShTaLog {
    parameter t.
    log "T+" + round(time:seconds - ShT0, 1) + " " + t to "0:/shtaem.log".
}

function ShTaYk {
    parameter x.
    if x < 24 return 1 - 0.022 * x.
    if x < 34 return 9.
    return -0.72.
}

function ShTaGain {
    parameter la.
    local my is ShTaIp(ShTaMy, ShTaMa) * ShTaYk(ShTaBm * ShTaSb).
    set ShTaKk to list(
        ShTaI[0] * constant:degtorad / ShTaIp(ShTaMp, ShTaMa),
        ShTaI[1] * constant:degtorad / ShTaIp(ShTaMr, ShTaMa),
        ShTaI[2] * constant:degtorad / my,
        0.8 * ShTaIp(ShTaMa0, ShTaMa) * ShTaIp(ShTaMr, ShTaMa) / my,
        la,
        ShTaIp(ShTaTr, ShTaMa)
    ).
}

function ShTaArm {
    if ShTaOn return.
    set ShTaOn to true.
    set ShTaIn to list(0, 0, 0).
    set ShTaRt to list(0, 0, 0).
    set ShTaTd to 0.
    when not ShTaOn or time:seconds > ShTaTd + 0.035 then {
        if ShTaOn ShTaDap().
        return ShTaOn.
    }
}

function ShTaPl {
    parameter sg, psd, vh.
    local dx is -ShTaXf - ShTaX.
    local dy is sg * ShTaRh - ShTaY.
    local dc is sqrt(dx ^ 2 + dy ^ 2).
    local ps is arctan2(dy, dx) - sg * arcsin(min(1, ShTaRh / dc)).
    local az is abs(ShTaWr(ps - psd)).
    return sqrt(max(0, dc ^ 2 - ShTaRh ^ 2)) + ShTaRh * constant:degtorad * max(0, mod(mod(-ps * sg, 360) + 390, 360) - 30)
        + min(15000, vh ^ 2 / 6.9) * (az * constant:degtorad - sin(az)).
}

function ShTaGuide {
    local dt is ShLim(time:seconds - ShTaT, 0.02, 1).
    set ShTaT to time:seconds.
    local uu is up:vector.
    local tp is ShTaPt[0]:position.
    local fx is vxcl(uu, ShTaPt[1]:position - tp):normalized.
    local ry is vxcl(fx, vxcl(uu, ShTaPt[2]:position - tp)):normalized.
    local vs is ship:velocity:surface.
    local vm is max(1, vs:mag).
    local vv is vdot(vs, uu).
    local xd is vdot(vs, fx).
    local yd is vdot(vs, ry).
    local vh is max(1, sqrt(xd ^ 2 + yd ^ 2)).
    set ShTaX to -vdot(tp, fx).
    set ShTaY to -vdot(tp, ry).
    if time:seconds > ShTaTs {
        set ShTaTs to time:seconds + 2.
        set ShTaEl to max(0, ShTaPt[1]:terrainheight).
    }
    set ShTaH to altitude - ShTaEl - 5.
    local qk is ship:q * constant:atmtokpa.
    local rho is 2 * qk * 1000 / vm ^ 2.
    if rho > 0 set ShTaMa to vm / sqrt(1.4 * body:atm:altitudepressure(altitude) * constant:atmtokpa * 1000 / rho).
    local gg is body:mu / (body:radius + altitude) ^ 2 - vh ^ 2 / (body:radius + altitude).
    if ShTaV > 0 set ShTaD to ShTaD + (ShLim((ShTaV - vm) / dt - gg * vv / vm, 0, 40) - ShTaD) * min(1, dt).
    set ShTaV to vm.
    if ShTaPh = 5 {
        ShTaRoll(vh, uu, fx).
        return.
    }
    local psd is arctan2(yd, xd).
    if ShTaSg = 0 set ShTaSg to choose 1 if ShTaY > 0 else -1.
    if ShTaPh = 1 and ShTaPl(-ShTaSg, psd, vh) < ShTaPl(ShTaSg, psd, vh) - 2000 set ShTaSg to -ShTaSg.
    local dx is -ShTaXf - ShTaX.
    local dy is ShTaSg * ShTaRh - ShTaY.
    local dc is sqrt(dx ^ 2 + dy ^ 2).
    local rt is sqrt(max(0, dc ^ 2 - ShTaRh ^ 2)).
    local ps is arctan2(dy, dx) - ShTaSg * arcsin(min(1, ShTaRh / dc)).
    set ShTaHt to rt / vh - 3.
    set ShTaRr to dc - ShTaRh.
    set ShTaPs to max(0, mod(mod(-ps * ShTaSg, 360) + 390, 360) - 30).
    set ShTaAz to ShTaWr(ps - psd).
    local rd is ShTaRef(max(0, -ShTaX)).
    if ShTaPh = 1 and ShTaSt = 0 and ShTaH + vm ^ 2 / 19.62 - rd[0] - rd[1] ^ 2 / 19.62 < 2500 and abs(ShTaY) < 500 and abs(psd) < 15 and ShTaX < 0 and ShTaX > -ShTaXf - 1500 {
        set ShTaPh to 3.
        ShTaLog("DIRECT").
    }
    if ShTaPh >= 3 {
        set ShTaR to -ShTaX.
        set ShTaAz to ShTaWr(-psd).
    } else set ShTaR to rt + ShTaRh * constant:degtorad * ShTaPs + ShTaXf.
    if ShTaPh = 1 set ShTaR to ShTaR + min(15000, vh ^ 2 / 6.9) * (abs(ShTaAz) * constant:degtorad - sin(abs(ShTaAz))).
    local rf is ShTaRef(ShTaR).
    set ShTaHr to rf[0].
    set ShTaEe to ShTaH + vm ^ 2 / 19.62 - rf[0] - rf[1] ^ 2 / 19.62.
    local bl is choose 35 if ShTaMa > 1 else 45.
    local bc is 0.
    if ShTaPh = 1 {
        if rt > 7000 set ShTaXf to ShLim(ShTaXf + 0.04 * (ShTaEe - ShLim(ShTaEe, -600, 600)) * dt, 4500, 9000).
        if ShTaSt = 0 and ShTaEe > 4000 and rt > 6000 {
            set ShTaSt to -ShTaSg.
            ShTaLog("S-TURN " + round(ShTaEe)).
        }
        if ShTaSt <> 0 and ShTaEe < 2000 {
            set ShTaSt to 0.
            ShTaLog("ACQ " + round(ShTaEe)).
        }
        set bc to 1.6 * (ShTaAz + 100 * ShTaSt).
        if ShTaSt = 0 and abs(ShTaAz) < 45 and (rt < vh * 3 or dc < ShTaRh * 1.03) {
            set ShTaPh to 2.
            ShTaLog("HDG " + round(ShTaPs)).
        }
    }
    if ShTaPh = 2 {
        local dd is -(dx * xd + dy * yd) / dc.
        set bc to ShTaSg * (arctan(vh ^ 2 / 9.81 / ShTaRh) + ShLim(0.08 * (dc - ShTaRh), -25, 25) + 1.1 * dd).
        if ShTaPs < 4 or (ShTaPs < 25 and abs(ShTaY) < 250) {
            set ShTaPh to 3.
            ShTaLog("PREFINAL y " + round(ShTaY) + " h " + round(ShTaH)).
        }
    }
    if ShTaPh >= 3 {
        set bc to -(ShLim(0.07 * ShTaY, -20, 20) + 1.0 * yd).
        set bl to choose 40 if ShTaH > 1500 else choose 25 if ShTaH > 200 else 8.
    }
    set ShTaGb to ShLim(bc, -bl, bl).
    if not ShCsR set ShTaBc to ShTaGb.
    local hc is -rf[2] * vh + ShLim(0.15 * (rf[0] - ShTaH), -45, 45).
    local ac is 0.
    local kv is 0.5.
    local hf is -(1.2 + sqrt(2 * ShTaFa * max(0, ShTaH + vv * (choose 1.3 if ShTaPh = 3 else 0.5)))).
    if ShTaPh = 3 and ShTaH < 500 and hf >= vv {
        set ShTaPh to 4.
        ShTaLog("FLARE h " + round(ShTaH) + " x " + round(ShTaX) + " v " + round(vm)).
    }
    if ShTaPh = 4 {
        set hc to hf.
        set ac to choose ShTaFa if hf < -1.3 else 0.
        set kv to 1.8.
    }
    local cg is vh / vm.
    local lm is (gg + ShTaD * vv / vm + ac + ShLim(kv * (hc - vv), -6, 9)) / max(0.5, cos(ShTaBc) * cg).
    local la is ShTaIp(ShTaL, ShTaMa).
    ShTaGain(la).
    local ax is ShTaIp(ShTaAx, ShTaMa) + (choose 3 if ShTaPh = 4 else 0).
    local ar is ShLim(lm, 1, 24) * ship:mass / max(0.3, qk) / la + ShTaAi.
    if ar > 1 and ar < ax set ShTaAi to ShLim(ShTaAi + 0.03 * ShLim(hc - vv, -15, 15) * dt, -4, 4).
    local ar1 is choose 8 if ShTaPh = 4 else 3.
    set ar to ShLim(ar, choose 5 if ShTaMa > 1 else 2, ax).
    set ShTaGa to ar.
    set ShTaGf to -arcsin(min(1, -hf / vm)).
    if not ShCsP set ShTaAc to ShTaAc + ShLim(ar - ShTaAc, -ar1 * dt, ar1 * dt).
    local sb is 0.4 + ShTaEe / ShLim(ShTaR / 20, 120, 2500).
    if ShTaPh = 4 set sb to (vm - 78) / 20.
    if ShCsB set sb to 1 - ship:control:pilotmainthrottle.
    if sb > 0.5 and sb < 0.85 set sb to choose 0.85 if ShTaSb > 0.67 else 0.5.
    set ShTaSc to ShLim(sb, 0, 1).
    ShBrk(ShLim(ShTaSc, ShTaSb - dt, ShTaSb + dt)).
    if ShTaPh >= 3 and ShTaH < 500 and not gear gear on.
    if rcs rcs off.
    if ShTaPh >= 3 and (ship:status = "LANDED" or ShTaH < -4) {
        set ShTaPh to 5.
        ShTaLog("TOUCHDOWN x " + round(ShTaX) + " y " + round(ShTaY, 1) + " v " + round(vm, 1) + " vv " + round(vv, 1) + " a " + round(ShTaAc, 1) + " el " + round(altitude, 1)).
        lock wheelsteering to ShTaWp.
        ShBrk(1).
    }
}

function ShTaDb {
    parameter k.
    for p in ship:partsnamed("benjee10.shuttle.mainGear") {
        if p:hasmodule("ModuleWheelBrakes") {
            local md is p:getmodule("ModuleWheelBrakes").
            if md:hasfield("brakes") md:setfield("brakes", 60 + (choose k if vdot(p:position, ship:facing:starvector) > 0 else -k)).
        }
    }
    for p in ship:partsnamed("benjee10.shuttle.noseGear") {
        if p:hasmodule("ModuleWheelBrakes") {
            local md is p:getmodule("ModuleWheelBrakes").
            if md:hasfield("brakes") md:setfield("brakes", 0).
        }
    }
}

function ShTaRoll {
    parameter vh, uu, fx.
    set ShTaR to -ShTaX.
    set ShTaBc to 0.
    set ShTaAc to max(0, ShTaAc - 0.3).
    local wp is ShTaPt[0]:position + fx * (ShTaX + max(150, 4 * vh)).
    set ShTaWp to body:geopositionof(wp).
    set ShTaWb to arctan2(vdot(wp, vcrs(uu, ship:facing:forevector):normalized), vdot(wp, vxcl(uu, ship:facing:forevector):normalized)).
    if vh < 65 and not brakes brakes on.
    ShTaDb(choose ShLim(20 * ShTaWb, -60, 60) if vh > 5 else 0).
    if vh < 2 {
        ShTaLog("STOP x " + round(ShTaX) + " y " + round(ShTaY, 1)).
        unlock wheelsteering.
        set ship:control:neutralize to true.
        ShBrk(0).
        ShTaDb(0).
        set ShTaPh to 6.
        set ShMsg to "WHEELS STOP".
        sas on.
    }
}

function ShTaDap {
    local dt is time:seconds - ShTaTd.
    if dt < 0.035 return.
    local fv is ship:facing:forevector.
    local tv is ship:facing:topvector.
    local sv is ship:facing:starvector.
    set ShTaTd to time:seconds.
    if dt > 0.7 {
        set ShTaFv to fv.
        set ShTaTv to tv.
        return.
    }
    ShCsStk(dt).
    local rd is constant:radtodeg / dt.
    local w is min(1, dt / 0.08).
    local df is fv - ShTaFv.
    set ShTaRt[0] to ShTaRt[0] + (vdot(df, tv) * rd - ShTaRt[0]) * w.
    set ShTaRt[1] to ShTaRt[1] + (vdot(tv - ShTaTv, sv) * rd - ShTaRt[1]) * w.
    set ShTaRt[2] to ShTaRt[2] + (vdot(df, sv) * rd - ShTaRt[2]) * w.
    set ShTaFv to fv.
    set ShTaTv to tv.
    local vs is ship:velocity:surface.
    local vm is max(30, vs:mag).
    local vh is vs:normalized.
    local uu is up:vector.
    local al is arctan2(-vdot(vh, tv), vdot(vh, fv)).
    local be is arcsin(max(-1, min(1, vdot(vh, sv)))).
    local n is (uu - vh * vdot(uu, vh)):normalized.
    local ph is arctan2(-vdot(sv, n), vdot(tv, n)).
    local qq is max(0.4, ship:q * constant:atmtokpa).
    set ShTaSt4 to list(al, be, ph).
    local pc is (choose 2 if ShTaPh = 4 else 0.8) * (ShTaAc - al).
    local pm is choose 10 if ShTaPh = 4 else 4.
    set pc to max(-pm, min(pm, pc)).
    local bd is ShTaBc - ph.
    if bd > 180 set bd to bd - 360.
    if bd < -180 set bd to bd + 360.
    local rm is choose ShTaRm if al > 23 else 10.
    local rc is max(-rm, min(rm, (choose 0.35 if al > 23 else 0.6) * bd)).
    local ca is cos(al).
    local rw is rc * sin(al).
    if ShTaPh = 5 {
        set pc to max(-4, min(4, -0.6 * (90 - vang(uu, fv)))).
        set rc to 0.
        set rw to max(-3, min(3, 0.6 * ShTaWb)).
    } else set pc to pc + max(-6, min(10, (qq * ShTaKk[4] * al / ship:mass - 9.7 * vdot(tv, uu)) / vm * constant:radtodeg)).
    local ep is pc - ShTaRt[0].
    local gt is 9.81 * sin(ph) / vm * constant:radtodeg.
    if al > 23 and al < 60 {
        local rx is (ShTaRt[2] - gt) / sin(al).
        set rc to max(rx - ShTaRx, min(rx + ShTaRx, rc)).
    }
    local er is rc * ca - ShTaRt[1].
    set ShTaIn[0] to max(-60, min(60, ShTaIn[0] + 1.0 * ep * dt)).
    set ShTaIn[1] to max(-20, min(20, ShTaIn[1] + 0.3 * er * dt)).
    local pu is ShTaKk[5] * ShTaAc + ((choose 3 if ShTaMa < 0.8 else 1.8) * ep + ShTaIn[0]) * ShTaKk[0] / qq.
    local ru is (1.5 * er + ShTaIn[1]) * ShTaKk[1] / qq.
    set pu to max(choose ShTaPn if al > 23 else -0.85, min(0.85, pu)).
    set ru to max(-0.22, min(0.22, ru)).
    local yu is (0.2 * be - 0.9 * (ShTaRt[2] - rw - gt)) * ShTaKk[2] / qq - ru * ShTaKk[3].
    set yu to max(-0.8, min(0.8, yu)).
    set ShTaU[0] to pu.
    set ShTaU[1] to ru.
    set ShTaU[2] to yu.
    set ship:control:pitch to pu.
    set ship:control:roll to ru.
    set ship:control:yaw to yu.
}

function ShTaTlm {
    if time:seconds < ShTaLg return.
    set ShTaLg to time:seconds + (choose 0.2 if time:seconds < ShTaT0 + 40 or ShTaPh >= 4 else 1).
    ShTaLog("ph " + ShTaPh + (choose " P" if ShCsP else "") + (choose " R" if ShCsR else "") + (choose " B" if ShCsB else "") + " x " + round(ShTaX) + " y " + round(ShTaY) + " h " + round(ShTaH) + " hr " + round(ShTaHr) + " R " + round(ShTaR) + " Ee " + round(ShTaEe) + " v " + round(ship:velocity:surface:mag, 1) + " vv " + round(ship:verticalspeed, 1) + " m " + round(ShTaMa, 2) + " q " + round(ship:q * constant:atmtokpa, 2) +
        " aC " + round(ShTaAc, 1) + " a " + round(ShTaSt4[0], 1) + " be " + round(ShTaSt4[1], 1) + " bC " + round(ShTaBc, 1) + " b " + round(ShTaSt4[2], 1) + " az " + round(ShTaAz, 1) + " sb " + round(ShTaSb, 2) + " xf " + round(ShTaXf) + " u " + round(ShTaU[0], 2) + " " + round(ShTaU[1], 2) + " " + round(ShTaU[2], 2) + " D " + round(ShTaD, 1) + " el " + round(ShTaEl) + " rd " + round(alt:radar) +
        " w " + round(ShTaRt[0], 1) + " " + round(ShTaRt[1], 1) + " " + round(ShTaRt[2], 1) + " dt " + round(ShTaDt, 3) + " wb " + round(ShTaWb, 1) + " wr " + round(kuniverse:timewarp:rate, 1)).
}

function ShPhTaem {
    if ShTaPh = 0 ShTaInit().
    if ShTaPh = 6 {
        if ShTaOn ShTaHud().
        set ShTaOn to false.
        return.
    }
    set ShTaDt to time:seconds - ShTaTl.
    set ShTaTl to time:seconds.
    if time:seconds - ShTaT >= 0.2 {
        ShTaGuide().
        ShTaHud().
    }
    ShTaTlm().
}

function ShDrawTaem {
    local pg is choose 1 if ShTaR > 17000 else 2.
    local a is ShPut(ShPut(ShPut("", 2, ShMM + "/"), 18, "VERT SIT " + pg), 36, "1").
    ShSet(1, ShPut(a, 39, ShClock(time:seconds - ShT0))).
    local nm is choose "S-TURN" if ShTaSt <> 0 else list("ACQ", "ACQ", "HDG", "PRFNL", "FLARE", "ROLLOUT", "STOP")[ShTaPh].
    ShSet(2, ShPut("", 39, choose "CSS" if ShCsP or ShCsR else "AUTO")).
    ShSet(3, "     " + nm).
    ShSet(16, ShPut("", 24, "RNG   " + ShPadL(ShFix(max(0, ShTaR) / 1000, 1), 6))).
    ShSet(17, ShPut("", 24, "ΔAZ   " + ShSgn(ShTaAz, 4, 1))).
    ShSet(18, ShPut("", 24, "BANK  " + ShPadL(round(ShTaBc), 6))).
    ShSet(19, ShPut("", 24, "α CMD " + ShPadL(round(ShTaAc), 6))).
    ShSet(20, ShPut("", 24, "SPD BK" + ShPadL(round(ShTaSc * 100), 6))).
    ShSet(21, ShPut("", 24, "KEAS  " + ShPadL(round(sqrt(2 * ship:q * constant:atmtokpa * 1000 / 1.225) * 1.944), 6))).
    local xm is choose 60 if pg = 1 else 18.
    local hm is choose 28 if pg = 1 else 10.
    local x is 4 + ShTaR / 1000 / xm * 34.
    local y is 23 - ShTaH / 1000 / hm * 18.
    ShMove("sh", x > 3 and x < 42 and y > 3 and y < 24, x, y).
    ShMove("ra", true, 48, 14 - ShLim(ShTaEe / (choose 3000 if pg = 1 else 600), -1.4, 1.4) * 6).
}
