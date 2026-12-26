@lazyglobal off.

global ShMedMn is "main".
global ShMedPg is "".
global ShMedBox is 0.
global ShMedBg is "main".
global ShFaults is list().
global ShFaultPv is "".
global ShPfDots is list("h0", "h1", "h2", "h3", "h4", "h5", "h6", "h7", "h8", "c0", "c1", "c2", "c3", "c4", "d0", "d1", "d2").

function ShMedInit {
    parameter box, pf.
    set ShMedBg to ShMedMn.
    box:addspacing(round(5 * ShScl)).
    set ShMedBox to ShZero(box:addlabel("")).
    set ShMedBox:style:border:h to 0.
    set ShMedBox:style:border:v to 0.
    set ShMedBox:style:margin:left to round(26 * ShScl).
    set ShMedBox:style:width to round(530 * ShScl).
    set ShMedBox:style:height to round(80 * ShScl).
    set ShMedBox:style:bg to ShIm + "mn_" + ShMedMn.
    box:addspacing(round(12 * ShScl)).
    local rw is ShZero(box:addhlayout()).
    rw:addspacing(round(41 * ShScl)).
    for i in range(0, 6) {
        local b is ShZero(rw:addbutton("")).
        set b:style:width to round(58 * ShScl).
        set b:style:height to round(32 * ShScl).
        set b:style:border:h to 0.
        set b:style:border:v to 0.
        for st in list(b:style:normal, b:style:on, b:style:focused, b:style:focused_on) {
            set st:bg to ShIm + "m_key".
        }
        set b:style:hover:bg to ShIm + "m_key_hv".
        set b:style:hover_on:bg to ShIm + "m_key_hv".
        set b:style:active:bg to ShIm + "m_key_dn".
        set b:style:active_on:bg to ShIm + "m_key_dn".
        local kd is pf + i.
        set b:onclick to {
            ShKeys:push(kd).
        }.
        rw:addspacing(round(88 * ShScl * (i + 1)) - round(88 * ShScl * i) - round(58 * ShScl)).
    }
}

function ShMedKey {
    parameter k.
    if ShMedMn = "main" {
        if k = "M1" {
            set ShMedMn to "flt".
            set ShMedPg to "pfd".
        } else if k = "M2" {
            set ShMedMn to "sub".
            set ShMedPg to "omp".
        } else if k = "M3" {
            set ShMedPg to "".
        } else if k = "M4" {
            set ShMedMn to "mnt".
            set ShMedPg to "flts".
        }
    } else if k = "M0" set ShMedMn to "main".
    else if k = "M3" {
        set ShMedPg to "".
        set ShMedMn to "main".
    } else if ShMedMn = "flt" and k = "M1" set ShMedPg to "pfd".
    else if ShMedMn = "sub" and k = "M1" set ShMedPg to "omp".
    else if ShMedMn = "sub" and k = "M2" set ShMedPg to "spi".
    else if ShMedMn = "sub" and k = "M4" {
        set ShMedMn to "dmp".
        set ShMedPg to "".
        set ShSpec to 51.
        if not ShDmG ShDmPlan().
    } else if ShMedMn = "dmp" and (k = "M1" or k = "M2" or k = "M4") {
        set ShMedPg to "".
        set ShSpec to 51.
        ShDmItem(choose 6 if k = "M1" else choose 7 if k = "M2" else 8, list()).
    } else if ShMedMn = "mnt" and k = "M1" set ShMedPg to "flts".
    ShMedMb().
}

function ShMedMb {
    if ShMedBg <> ShMedMn {
        set ShMedBg to ShMedMn.
        set ShMedBox:style:bg to ShIm + "mn_" + ShMedMn.
    }
}

function ShMedLog {
    if ShMsg = ShFaultPv return.
    set ShFaultPv to ShMsg.
    if ShMsg = "" or ShMsg = "COMPUTING" return.
    ShFaults:insert(0, list(time:seconds - ShT0, ShMsg)).
    if ShFaults:length > 15 ShFaults:remove(15).
}

function ShDrawPfd {
    local uu is up:vector.
    local fc is ship:facing.
    local pt is 90 - vang(uu, fc:forevector).
    local rl is arctan2(-vdot(fc:starvector, uu), vdot(fc:topvector, uu)).
    local hd is mod(arctan2(vdot(fc:forevector, heading(90, 0):vector), vdot(fc:forevector, heading(0, 0):vector)) + 360, 360).
    local vs is ship:velocity:surface.
    local vm is vs:mag.
    local vh is vs:normalized.
    local qk is ship:q * constant:atmtokpa.
    local ps is body:atm:altitudepressure(altitude) * constant:atmtokpa.
    local mc is "    ".
    if ps > 0.000001 and qk > 0.001 set mc to ShFix(sqrt(qk / 0.7 / ps), 2).
    ShSet(1, ShPut(ShPut("", 21, "A/E PFD"), 39, ShClock(time:seconds - ShT0))).
    ShSet(3, "  KEAS         R " + ShPadL(round(rl), 4) + "  P " + ShPadL(round(pt), 4) + "  Y " + ShPadL(round(hd), 3) + "       H").
    ShSet(4, ShPadL(round(sqrt(2 * qk * 1000 / 1.225) * 1.944), 6) + ShPadL(ShFix(altitude / 1000, 1), 44)).
    ShSet(7, ShPut("  M/VR", 46, "HDOT")).
    ShSet(8, ShPadL(mc, 6) + ShPadL(round(ship:verticalspeed), 44)).
    ShSet(11, ShPut("  ALPHA", 46, " NZ")).
    ShSet(12, ShPadL(ShFix(arctan2(-vdot(vh, fc:topvector), vdot(vh, fc:forevector)), 1), 6) + ShPadL((choose "-" if ShSpG:y < 0 else "") + ShFix(ShSpG:y, 1), 44)).
    ShSet(15, ShPut("  BETA", 46, " NY")).
    ShSet(16, ShPadL((choose "-" if vdot(vh, fc:starvector) < 0 else "") + ShFix(abs(arcsin(ShLim(vdot(vh, fc:starvector), -1, 1))), 1), 6) + ShPadL((choose "-" if ShSpG:x < 0 else "") + ShFix(ShSpG:x, 2), 44)).
    ShSet(19, ShPut("  VI", 46, " VR")).
    ShSet(20, ShPadL(round(ship:velocity:orbit:mag), 6) + ShPadL(round(vm), 44)).
    ShMove("pl", true, 26, 13).
    local cr is cos(rl).
    local sr is sin(rl).
    local n is 0.
    for ln in list(list(0, 11, 2), list(20, 3, 3), list(-20, 3, 3)) {
        for i in range(0, ln[1]) {
            local xx is (i - (ln[1] - 1) / 2) * 10 * ln[2].
            local yy is ShLim(pt - ln[0], -60, 60) * 3.5.
            if abs(pt - ln[0]) > 38 set yy to 999.
            local cx is xx * cr + yy * sr.
            local cy is yy * cr - xx * sr.
            ShMove(ShPfDots[n], cx ^ 2 + cy ^ 2 < 19000, 26 + cx / 10, 13 + cy / 17).
            set n to n + 1.
        }
    }
}

function ShDrawOmp {
    ShSet(1, ShPut(ShPut("", 21, "OMS / MPS"), 39, ShClock(time:seconds - ShT0))).
    local lf is 0.
    local mo is 0.
    for rs in ship:resources {
        if rs:name = "LiquidFuel" and rs:capacity > 0 set lf to rs:amount / rs:capacity * 100.
        if rs:name = "MonoPropellant" and rs:capacity > 0 set mo to rs:amount / rs:capacity * 100.
    }
    local lh is choose 100 * ShLh() / ShLh0 if ShMM <= 103 else 0.
    local pc is list(0, 0, 0, 0, 0).
    for en in ship:partsnamed(ShPnOms) {
        local ix is choose 0 if vdot(en:position - ship:position, ship:facing:starvector) < 0 else 1.
        if en:maxthrust > 0 set pc[ix] to 100 * en:thrust / en:maxthrust.
    }
    for en in ship:partsnamed(ShPnMain) {
        local sd is vdot(en:position - ship:position, ship:facing:starvector).
        local ix is choose 2 if sd < -0.3 else choose 4 if sd > 0.3 else 3.
        if en:maxthrust > 0 set pc[ix] to 100 * en:thrust / en:maxthrust.
    }
    ShSet(3, ShPut(ShPut(ShPut("", 9, "OMS"), 21, "RCS"), 38, "MPS")).
    ShSet(5, ShPut(ShPut(ShPut(ShPut(ShPut(ShPut(ShPut("", 3, "PRPLT"), 9, "PC L"), 14, "PC R"), 20, "PRPLT"), 27, "LH2"), 33, "PC L"), 38, "PC C PC R")).
    ShSet(20, "   " + ShPadL(round(lf), 3) + "   " + ShPadL(round(pc[0]), 3) + "  " + ShPadL(round(pc[1]), 3) + "   " + ShPadL(round(mo), 3) + "   " + ShPadL(round(lh), 3) + "    " + ShPadL(round(pc[2]), 3) + "  " + ShPadL(round(pc[3]), 3) + "  " + ShPadL(round(pc[4]), 3)).
    local n is 0.
    for x in list(list(5, lf), list(11, pc[0]), list(16, pc[1]), list(22, mo), list(28, lh), list(35, pc[2]), list(40, pc[3]), list(45, pc[4])) {
        ShMove("t" + n, true, x[0] - 1.4, 18.5 - ShLim(x[1], 0, 110) / 110 * 11).
        set n to n + 1.
    }
}

function ShDrawSpi {
    ShSet(1, ShPut(ShPut("", 17, "SURFACE POSITION"), 39, ShClock(time:seconds - ShT0))).
    ShSet(3, ShPut(ShPut(ShPut("", 9, "ELEVONS  DEG"), 28, "BDY FLP"), 39, "RUDDER  DEG")).
    ShSet(4, ShPut(ShPut("", 4, "L OB  L IB  R IB  R OB"), 30, "DEG")).
    local up0 is choose ShTaU[0] if ShTaOn else 0.
    local ur0 is choose ShTaU[1] if ShTaOn else 0.
    local uy0 is choose ShTaU[2] if ShTaOn else 0.
    local s is "".
    local n is 0.
    for x in list(list(-1, 1.67), list(-1, 2.84), list(1, 2.84), list(1, 1.67)) {
        local dg is 35 * ShLim(-up0 - x[0] * x[1] * ur0, -1, 1).
        ShMove("t" + n, true, 3.8 + 6 * n, 13 + dg / 35 * 6).
        set s to ShPut(s, 5 + 6 * n, ShSgn(dg, 2, 0)).
        set n to n + 1.
    }
    ShSet(21, ShPut(ShPut(s, 30, ShSgn(-20 * up0, 2, 0)), 43, ShSgn(35 * uy0, 2, 0))).
    ShMove("t4", true, 29.8, 13 - 20 * up0 / 35 * 6).
    ShMove("vi", true, 44 + uy0 * 7, 6.6).
    ShSet(12, ShPut("", 37, "SPEEDBRAKE  %")).
    ShSet(13, ShPut("", 37, "ACT " + ShPadL(round(100 * max(0, ShTaSb)), 4) + " CMD" + ShPadL(round(100 * ShTaSc), 4))).
    ShMove("hs", true, 37 + ShLim(ShTaSb, 0, 1) * 14, 16.6).
}

function ShDrawFlt {
    ShSet(1, ShPut(ShPut("", 21, "FAULT SUMM"), 39, ShClock(time:seconds - ShT0))).
    ShSet(3, "  TIME          MESSAGE").
    for i in range(0, 15) ShSet(5 + i, choose "  " + ShClock(ShFaults[i][0]) + "  " + ShFaults[i][1] if i < ShFaults:length else "").
}

function ShDrawMed {
    if ShMedPg = "pfd" ShDrawPfd().
    else if ShMedPg = "omp" ShDrawOmp().
    else if ShMedPg = "spi" ShDrawSpi().
    else ShDrawFlt().
}
