@lazyglobal off.

global ShIncl is 28.6.
global ShAp is 120000.
global ShPe is 120000.
global ShMecoAlt is 86000.
global ShMecoPe is 25000.
global ShMaxG is 3.
global ShThrMin is 0.67.
global ShPegThr is 1.
global ShG0 is 9.80665.
global ShPegHold is 6.
global ShFrMax is 0.75.
global ShQ1 is 24.
global ShQ2 is 32.
global ShQThr is 0.67.

global ShTabV is list(0, 50, 80, 120, 160, 240, 340, 480, 650, 850, 1100, 1400, 1700).
global ShTabP is list(90, 90, 82, 71, 63, 62, 59, 54, 49, 44, 37, 28, 18).

global ShN2V is list(1560, 1710, 1859, 2009, 2158, 2308, 2458, 2607, 2757, 2906, 3056, 3206, 3355, 3505, 3654, 3804).
global ShN2D is list(889, 681, 551, 453, 373, 307, 252, 206, 168, 138, 115, 97, 86, 81, 82, 88).
global ShRb is 0.
global ShRT is 0.
global ShVrT is 0.
global ShHT is 0.
global ShEnT is 0.
global ShPegA is 0.
global ShPegB is 0.
global ShPegT is 0.
global ShPegT0 is 0.
global ShPegOn is false.
global ShThrCmd is 1.
global ShTgo is 0.
global ShMeco is false.
global ShFr is 0.
global ShVn is 0.

function ShClamp {
    parameter x, a, b.
    return max(a, min(b, x)).
}

function ShTarget {
    parameter rb, mu.
    set ShRb to rb.
    local ra is rb + ShAp.
    local rp is rb + min(ShMecoPe, ShPe).
    set ShRT to rb + max(82000, min(ShMecoAlt, ShAp - 8000)).
    set ShHT to sqrt(2 * mu * ra * rp / (ra + rp)).
    set ShEnT to -mu / (ra + rp).
    local vt is ShHT / ShRT.
    set ShVrT to sqrt(max(0, 2 * (ShEnT + mu / ShRT) - vt ^ 2)).
}

function ShAzI {
    parameter lat, south.
    local az is arcsin(ShClamp(cos(ShIncl) / cos(lat), -1, 1)).
    if south return 180 - az.
    return az.
}

function ShAzRel {
    parameter lat, vRot, south.
    local az is ShAzI(lat, south).
    local vt is ShHT / ShRT.
    local rel is arctan2(vt * sin(az) - vRot, vt * cos(az)).
    if rel < 0 return rel + 360.
    return rel.
}

function ShPlane {
    parameter nn, ee, lat, south.
    local az is ShAzI(lat, south).
    return (nn * sin(az) - ee * cos(az)):normalized.
}

function ShPitch {
    parameter vl.
    local n is ShTabV:length - 1.
    if vl >= ShTabV[n] return ShTabP[n].
    local i is 1.
    until vl < ShTabV[i] {
        set i to i + 1.
    }
    local k is (vl - ShTabV[i - 1]) / (ShTabV[i] - ShTabV[i - 1]).
    return ShTabP[i - 1] + (ShTabP[i] - ShTabP[i - 1]) * max(0, k).
}

function ShAtmoThr {
    parameter qd.
    return 1 - (1 - ShQThr) * ShClamp((qd - ShQ1) / (ShQ2 - ShQ1), 0, 1).
}

function ShBurnTime {
    parameter dv, ff, ve, mm.
    local md is ff / ve.
    local aMax is ShMaxG * ShG0.
    local mG is ff / aMax.
    local mF is ff * ShThrMin / aMax.
    local tt is 0.
    local rest is dv.
    if mm > mG {
        local dv1 is ve * ln(mm / mG).
        if rest <= dv1 return mm / md * (1 - constant:e ^ (-rest / ve)).
        set tt to (mm - mG) / md.
        set rest to rest - dv1.
        set mm to mG.
    }
    if mm > mF {
        local dv2 is ve * ln(mm / mF).
        if rest <= dv2 return tt + rest / aMax.
        set tt to tt + dv2 / aMax.
        set rest to rest - dv2.
        set mm to mF.
    }
    return tt + mm / (md * ShThrMin) * (1 - constant:e ^ (-rest / ve)).
}

function ShPegCycle {
    parameter now, mu, rr, vr, vt, acc, ve, ff, mm, glim.
    local tau is ve / acc.
    local tg is max(1, ShPegT - (now - ShPegT0)).
    local b0 is 0.
    local b1 is 0.
    local c0 is 0.
    local c1 is 0.
    local accEnd is acc.
    if glim {
        set b0 to acc * tg.
        set b1 to acc * tg ^ 2 / 2.
        set c0 to b1.
        set c1 to acc * tg ^ 3 / 6.
    } else {
        set tg to min(tg, 0.99 * tau).
        set b0 to -ve * ln(1 - tg / tau).
        set b1 to b0 * tau - ve * tg.
        set c0 to b0 * tg - b1.
        set c1 to c0 * tau - ve * tg ^ 2 / 2.
        set accEnd to min(acc / (1 - tg / tau), ShMaxG * ShG0).
    }
    local z1 is ShVrT - vr.
    local z2 is ShRT - rr - vr * tg.
    local det is b0 * c1 - b1 * c0.
    if abs(det) < 0.000001 return.
    local aa is (z1 * c1 - b1 * z2) / det.
    local bb is (b0 * z2 - c0 * z1) / det.
    local cc is (mu / rr ^ 2 - vt ^ 2 / rr) / acc.
    local cT is (mu / ShRT ^ 2 - ShHT ^ 2 / ShRT ^ 3) / accEnd.
    local fr is ShClamp(aa + cc, -ShFrMax, ShFrMax).
    local frT is ShClamp(aa + bb * tg + cT, -ShFrMax, ShFrMax).
    local fAvg is (sqrt(1 - fr ^ 2) + 4 * sqrt(1 - ((fr + frT) / 2) ^ 2) + sqrt(1 - frT ^ 2)) / 6.
    local dv is (ShHT - rr * vt) / ((rr + ShRT) / 2) / fAvg.
    set ShPegA to aa.
    set ShPegB to bb.
    set ShPegT to ShBurnTime(max(0, dv), ff, ve, mm).
    set ShPegT0 to now.
}

function ShPeg {
    parameter now, mu, rv, vv, nT, mm, fMax, ve.
    local ff is fMax * ShPegThr.
    local rr is rv:mag.
    local rh is rv:normalized.
    local vr is vdot(vv, rh).
    local th is vxcl(rh, vxcl(nT, vv)):normalized.
    local vt is vdot(vv, th).
    set ShVn to vdot(vv, nT).
    local rn is vdot(rv, nT).
    if vv:sqrmagnitude / 2 - mu / rr >= ShEnT set ShMeco to true.
    local aFull is ff / mm.
    local kG is ShClamp(ShMaxG * ShG0 / aFull, ShThrMin, 1).
    set ShThrCmd to kG * ShPegThr.
    local acc is aFull * kG.
    local glim is kG < 0.999.
    if not ShPegOn {
        set ShPegT to ShBurnTime(sqrt((ShHT / ShRT - vt) ^ 2 + (ShVrT - vr) ^ 2) * 1.15, ff, ve, mm).
        set ShPegT0 to now.
        set ShMecoAlt to ShClamp(rr - ShRb + (vr + ShVrT) / 2 * ShPegT, 82000, 100000).
        ShTarget(ShRb, mu).
        local k is 0.
        until k >= 12 {
            ShPegCycle(now, mu, rr, vr, vt, acc, ve, ff, mm, glim).
            set k to k + 1.
        }
        set ShPegOn to true.
    }
    set ShTgo to ShPegT - (now - ShPegT0).
    if ShTgo > ShPegHold and now - ShPegT0 >= 1 {
        ShPegCycle(now, mu, rr, vr, vt, acc, ve, ff, mm, glim).
        set ShTgo to ShPegT.
    }
    if ShTgo > ShPegHold {
        local cc is (mu / rr ^ 2 - vt ^ 2 / rr) / acc.
        set ShFr to ShClamp(ShPegA + ShPegB * (now - ShPegT0) + cc, -ShFrMax, ShFrMax).
    }
    local fn is 0.
    if ShTgo > 10 set fn to -(4 * ShVn / ShTgo + 6 * rn / ShTgo ^ 2) / acc.
    else if ShTgo > 2 set fn to -ShVn / (ShTgo * acc).
    set fn to ShClamp(fn, -0.3, 0.3).
    return (rh * ShFr + nT * fn + th * sqrt(max(0, 1 - ShFr ^ 2 - fn ^ 2))):normalized.
}

function ShBodyDir {
    parameter u, dn, tf, tt.
    local d is arctan2(tt, tf).
    local w is vxcl(u, dn):normalized.
    return list(u * cos(d) - w * sin(d), w * cos(d) + u * sin(d)).
}
