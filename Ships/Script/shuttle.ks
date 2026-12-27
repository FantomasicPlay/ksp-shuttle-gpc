@lazyglobal off.
clearscreen.
clearguis().
runoncepath("0:/shgd").
runoncepath("0:/shent").
runoncepath("0:/shtaem").
runoncepath("0:/shspec").
runoncepath("0:/shmeds").
runoncepath("0:/shcrt").
runoncepath("0:/shtgt").

global ShPnMain is "rmm.cotopaxi.sts".
if ship:partsnamed(ShPnMain):length = 0 set ShPnMain to "rmm.cotopaxi".
if ship:partsnamed(ShPnMain):length = 0 {
    set ShPnMain to "DIRECT.SSME.B".
    set ShPegThr to 0.67.
}
global ShPnSrb is "PC.4Seg.RSRM".
global ShPnSrbSep is "PC.RSRM.RadialDecoupler".
global ShPnEtSep is "oranges.ET.STS.Decoupler".
global ShPnOms is "benjee10.AJ10.v2".
global ShCount is 10.
global ShMainLead is 6.
global ShTowerH is 100.
global ShRollMax is 12.
global ShEtWait is 8.
global ShDotGo is 15.
global ShNdLd is false.
global ShSepT is 0.
global ShSepH is 4.
global ShSepR is 6.

global ShMM is 101.
global ShQuit is false.
global ShKeys is queue().
global ShPad is list().
global ShPadDone is false.
global ShMsg is "".
global ShRow is list().
global ShRowT is list().
global ShMk is lexicon().
global ShMon is 0.
global ShMonBg is "".
global ShGuiNext is 0.

global ShT0 is 0.
global ShT0Set is false.
global ShCounting is false.
global ShLit is false.
global ShAlt0 is ship:altitude.
global ShAz is 90.
global ShN is V(0, 0, 1).
global ShSrbPeak is 0.
global ShGLim is false.
global ShRollT0 is 0.
global ShRollA is 0.
global ShSteer is ship:facing.
global ShThr is 0.
global ShLh0 is 1.
global ShLogNext is 0.

global ShTig is 0.
global ShDv is list(0, 0, 0).
global ShEng is 1.
global ShLoaded is false.
global ShTimer is false.
global ShMnvr is false.
global ShGo is false.
global ShBurn is false.
global ShVgo is V(0, 0, 0).
global ShHaT is 0.
global ShHpT is 0.
global ShPrevT is 0.
global ShPrevV is V(0, 0, 0).

function ShLog {
    parameter s.
    log "T+" + round(time:seconds - ShT0, 1) + " " + s to "0:/shuttle.log".
}

function ShPadL {
    parameter s, n.
    return ("" + s):padleft(n).
}

function ShFix {
    parameter x, d.
    local a is round(abs(x), d).
    local s is "" + a.
    if d > 0 {
        if not s:contains(".") set s to s + ".".
        until s:length - s:find(".") > d {
            set s to s + "0".
        }
    }
    return s.
}

function ShSgn {
    parameter x, w, d.
    return (choose "-" if x < 0 else "+") + ShPadL(ShFix(x, d), w).
}

function Sh2 {
    parameter x.
    local s is "" + x.
    if s:length < 2 return "0" + s.
    return s.
}

function ShMet {
    return choose time:seconds - ShT0 if ShT0Set else 0.
}

function ShClock {
    parameter t.
    set t to floor(abs(t)).
    local dd is floor(t / 86400).
    local s is "" + dd.
    until s:length >= 3 {
        set s to "0" + s.
    }
    return s + "/" + Sh2(floor(mod(t, 86400) / 3600)) + ":" + Sh2(floor(mod(t, 3600) / 60)) + ":" + Sh2(mod(t, 60)).
}

function ShPut {
    parameter s, c, t.
    until s:length >= c - 1 {
        set s to s + " ".
    }
    return s:substring(0, c - 1) + t + (choose s:substring(c - 1 + t:length, s:length - c + 1 - t:length) if s:length > c - 1 + t:length else "").
}

function ShSet {
    parameter rr, t.
    if ShRowT[rr] <> t {
        set ShRowT[rr] to t.
        set ShRow[rr]:text to t.
    }
}

function ShZero {
    parameter w.
    set w:style:margin:h to 0.
    set w:style:margin:v to 0.
    set w:style:padding:h to 0.
    set w:style:padding:v to 0.
    return w.
}

function ShMark {
    parameter box, k, img, rr, c.
    local b is ShZero(box:addvlayout()).
    set b:style:width to 1.
    set b:style:height to 1.
    local l is ShZero(b:addlabel("")).
    set l:style:width to 2 * round(8 * ShScl).
    set l:style:height to 2 * round(8 * ShScl).
    set l:image to ShIm + "none".
    ShMk:add(k, list(l, img, false, rr, c)).
}

function ShMove {
    parameter k, vis, c, rr.
    local m is ShMk[k].
    if m[2] <> vis {
        set m[2] to vis.
        set m[0]:image to ShIm + "" + (choose m[1] if vis else "none").
    }
    if vis {
        set m[0]:style:margin:left to round((31 + 10 * c) * ShScl) - round(8 * ShScl) - m[4].
        set m[0]:style:margin:top to round((34 + 17 * rr) * ShScl) - round(8 * ShScl) - m[3].
    }
}

function ShPanel {
    parameter box, w, img.
    local p is ShZero(box:addvbox()).
    set p:style:border:h to 0.
    set p:style:border:v to 0.
    set p:style:width to round(w * ShScl).
    set p:style:height to round(660 * ShScl).
    set p:style:bg to ShIm + "" + img.
    return p.
}

function ShKeyBtn {
    parameter row, slug, code.
    local b is ShZero(row:addbutton("")).
    set b:style:width to round(54 * ShScl).
    set b:style:height to round(54 * ShScl).
    set b:style:border:h to 0.
    set b:style:border:v to 0.
    local base is ShIm + "k_" + slug.
    for st in list(b:style:normal, b:style:on, b:style:focused, b:style:focused_on) {
        set st:bg to base.
    }
    set b:style:hover:bg to base + "_hv".
    set b:style:hover_on:bg to base + "_hv".
    set b:style:active:bg to base + "_dn".
    set b:style:active_on:bg to base + "_dn".
    set b:onclick to {
        ShKeys:push(code).
    }.
}

global ShGui is gui(10).

function ShGuiInit {
    parameter gw, n.
    set ShRow to list().
    set ShRowT to list().
    set ShMk to lexicon().
    set ShMonBg to "".
    set gw:style:margin:h to 0.
    set gw:style:padding:h to 0.
    set gw:style:padding:v to 0.
    set gw:style:border:h to 0.
    set gw:style:border:v to 0.
    set gw:style:bg to ShIm + "none".
    local top is ShZero(gw:addhlayout()).
    set ShMon to ShPanel(top, 582, "mon_traj1").
    local ms is list(list("ship", "m_up"), list("p1", "m_o"), list("p2", "m_o"), list("l1", "m_lt"), list("l2", "m_lt"), list("vi", "m_dn"), list("sh", "m_sh"), list("d0", "m_dot"), list("d1", "m_dot"), list("d2", "m_dot"), list("ra", "m_rt"), list("ca", "m_ra"), list("cd", "m_la"),
                   list("rw", "m_o"), list("c0", "m_dot"), list("c1", "m_dot"), list("c2", "m_dot"), list("c3", "m_dot"), list("c4", "m_dot"), list("hs", "m_up"), list("hac", "none"), list("pl", "m_pl"),
                   list("p3", "m_o")).
    for i in range(0, 8) ms:add(list("t" + i, "m_rt")).
    for i in range(0, 9) ms:add(list("h" + i, "m_dot")).
    for r0 in range(0, 4) {
        local hb is ShZero(ShMon:addhlayout()).
        set hb:style:height to 1.
        for c0 in range(0, 10) {
            local ix is r0 * 10 + c0.
            if ix < ms:length ShMark(hb, ms[ix][0], ms[ix][1], r0, c0).
        }
    }
    ShMon:addspacing(round(43 * ShScl) - 4).
    local i is 0.
    until i > 26 {
        if i = 25 ShMon:addspacing(round(34 * ShScl)).
        if i = 0 {
            ShRow:add(0).
        } else {
            local l is ShZero(ShMon:addlabel("")).
            set l:style:margin:left to round(36 * ShScl).
            set l:style:width to round(520 * ShScl).
            set l:style:height to round(17 * ShScl * i) - round(17 * ShScl * (i - 1)).
            set l:style:font to "Consolas".
            set l:style:fontsize to round(18 * ShScl).
            set l:style:wordwrap to false.
            set l:style:align to "left".
            set l:style:textcolor to rgb(0.275, 0.922, 0.471).
            ShRow:add(l).
        }
        ShRowT:add("").
        set i to i + 1.
    }
    ShMedInit(ShMon, choose "M" if n = 1 else "N").
    if n = 2 {
        ShCsPanel(top).
        return.
    }
    local kb is ShPanel(top, 281, "kb").
    kb:addspacing(round(103 * ShScl)).
    for rw in list(list("fault", "FAULT", "sys", "SYS", "msg", "MSG", "ack", "ACK"), list("gpc", "GPC", "a", "A", "b", "B", "c", "C"),
                   list("io", "IO", "d", "D", "e", "E", "f", "F"), list("item", "ITEM", "1", "1", "2", "2", "3", "3"),
                   list("exec", "EXEC", "4", "4", "5", "5", "6", "6"), list("ops", "OPS", "7", "7", "8", "8", "9", "9"),
                   list("spec", "SPEC", "minus", "-", "0", "0", "plus", "+"), list("resume", "RESUME", "clear", "CLEAR", "dot", ".", "pro", "PRO")) {
        local rr is ShZero(kb:addhlayout()).
        rr:addspacing(round(28 * ShScl)).
        local j is 0.
        until j >= 8 {
            if j > 0 rr:addspacing(round(57 * ShScl * j / 2) - round(57 * ShScl * (j / 2 - 1)) - round(54 * ShScl)).
            ShKeyBtn(rr, rw[j], rw[j + 1]).
            set j to j + 2.
        }
        kb:addspacing(round(3 * ShScl)).
    }
}

function ShErr {
    set ShMsg to "ILLEGAL ENTRY".
}

function ShPadText {
    local s is "".
    for k in ShPad {
        if k = "ITEM" or k = "OPS" or k = "SPEC" set s to s + (choose k if ShPadDone or mod(time:seconds, 1) < 0.6 else "":padright(k:length)) + " ".
        else if k = "+" or k = "-" or k = "EXEC" or k = "PRO" set s to s + " " + k.
        else set s to s + k.
    }
    return s.
}

function ShKey {
    parameter k.
    set ShGuiNext to 0.
    if k:length = 2 {
        if k[0] = "D" ShCsKey(k).
        else {
            set ShDrI to choose 2 if k[0] = "M" else 1.
            ShCrKey(k).
        }
        return.
    }
    set ShDrI to 3 - ShFoc.
    if ShFoc = 2 set ShC2Au to false.
    if k = "FAULT" {
        set ShMedPg to choose "" if ShMedPg = "flts" else "flts".
        return.
    }
    if k = "RESUME" {
        if ShMedPg <> "" set ShMedPg to "".
        else set ShSpec to 0.
        return.
    }
    if k = "MSG" {
        set ShMsg to "".
        return.
    }
    if k = "ACK" or k = "SYS" return.
    if k = "CLEAR" {
        if ShPadDone or ShPad:length = 0 ShPad:clear().
        else ShPad:remove(ShPad:length - 1).
        set ShPadDone to false.
        return.
    }
    if ShPadDone {
        ShPad:clear().
        set ShPadDone to false.
    }
    if ShPad:length = 0 {
        if k = "EXEC" {
            ShPad:add("EXEC").
            set ShPadDone to true.
            ShExec().
        } else if k = "ITEM" or k = "OPS" or k = "SPEC" {
            ShPad:add(k).
        } else {
            ShErr().
        }
        return.
    }
    if k = "EXEC" or k = "PRO" {
        local h is ShPad[0].
        ShPad:add(k).
        set ShPadDone to true.
        if k = "EXEC" and h = "ITEM" ShItemEnd().
        else if k = "PRO" and h = "OPS" ShOps().
        else if k = "PRO" and h = "SPEC" ShSpecs().
        else ShErr().
        return.
    }
    if k:length > 1 or "ABCDEF":contains(k) {
        ShErr().
        return.
    }
    ShPad:add(k).
}

function ShItemEnd {
    local cur is "".
    local parts is list().
    local i is 1.
    until i >= ShPad:length - 1 {
        local k is ShPad[i].
        if k = "+" or k = "-" {
            parts:add(cur).
            set cur to choose "-" if k = "-" else "".
        } else {
            set cur to cur + k.
        }
        set i to i + 1.
    }
    parts:add(cur).
    local n is parts[0]:tonumber(-1).
    if n < 1 {
        ShErr().
        return.
    }
    local vals is list().
    set i to 1.
    until i >= parts:length {
        local x is parts[i]:tonumber(-999999).
        if x = -999999 {
            ShErr().
            return.
        }
        vals:add(x).
        set i to i + 1.
    }
    ShItem(n, vals).
}

function ShSpecs {
    local s is "".
    for i in range(1, ShPad:length - 1) set s to s + ShPad[i].
    local n is s:tonumber(0).
    if ShSpList:contains(n) {
        set ShSpec to n.
        if n = 51 and not ShDmG ShDmPlan().
        set ShMedPg to "".
    } else ShErr().
}

function ShOps {
    set ShSpec to 0.
    set ShMedPg to "".
    local s is "".
    local i is 1.
    until i >= ShPad:length - 1 {
        set s to s + ShPad[i].
        set i to i + 1.
    }
    local n is s:tonumber(0).
    if n = 101 and ShMM = 101 {
        ShHold().
    } else if n = 0 and (s = "000" or s = "0") and (ShMM = 101 or ShMM >= 106) and not ShBurn {
        set ShQuit to true.
    } else if (n = 201 or n = 202) and ShMM >= 105 and not ShBurn {
        if ShMM < 200 {
            set ShDv to list(0, 0, 0).
            set ShTig to 0.
            set ShLoaded to false.
            set ShMnvr to false.
            set ShGo to false.
        }
        set ShMM to n.
        if n = 201 ShPrograde().
        else if hasnode and not ShLoaded and abs(ShDv[0]) + abs(ShDv[1]) + abs(ShDv[2]) = 0 ShTgNode().
    } else if (n = 301 or n = 302 or n = 304) and ShMM >= 105 and not ShBurn {
        if n <> 301 and bays {
            set ShMsg to "PLBD OPEN".
        } else if n = 301 {
            set ShMM to 301.
            ShEnPlan().
            ShDmPlan().
            if ShCgChk() <> "" set ShMsg to ShCgChk().
        } else if n = 304 {
            if ShCgChk() <> "" set ShMsg to ShCgChk().
            set ShEnTm to 0.
            set ShMM to 304.
        } else if ShMM = 301 {
            set ShMM to 302.
        } else {
            ShErr().
        }
    } else if n = 106 and ShMM = 105 and not ShBurn {
        set ShMM to 106.
    } else {
        ShErr().
    }
}

function ShPrograde {
    sas on.
    wait 0.
    set navmode to "ORBIT".
    set sasmode to "PROGRADE".
}

function ShHold {
    set ShCounting to false.
    set ShLit to false.
    set ShT0Set to false.
    set ShThr to 0.
    for en in ship:partsnamed(ShPnMain) en:shutdown().
}

function ShItem {
    parameter n, vals.
    if ShSpec <> 0 {
        ShSpItem(n, vals).
        return.
    }
    if ShMM = 101 {
        if ShCounting or n < 10 or n + vals:length > 13 or vals:length = 0 {
            ShErr().
            return.
        }
        local a is list(ShIncl, ShAp / 1000, ShPe / 1000).
        local i is 0.
        until i >= vals:length {
            set a[n - 10 + i] to vals[i].
            set i to i + 1.
        }
        if vals:length = 1 and n = 11 set a[2] to min(a[2], a[1]).
        local la is abs(ship:latitude).
        if a[0] < la - 0.1 or a[0] > 180 - la + 0.1 or a[1] < 92 or a[2] < 82 or a[2] > a[1] {
            ShErr().
            return.
        }
        set ShIncl to a[0].
        set ShAp to a[1] * 1000.
        set ShPe to a[2] * 1000.
        ShAim().
        return.
    }
    if ShMM < 105 or ShMM = 106 or ShMM = 201 or ShMM > 302 or ShBurn {
        ShErr().
        return.
    }
    if n >= 36 and n <= 38 and vals:length = 0 and ShMM > 300 {
        if n = 38 ShDmStop().
        else if n = 36 set ShDmA to true.
        else if ShDmA and not ShDmG {
            if ShDmQ[2] = 0 set ShDmQ[2] to ShCgAmt(2) / 4.
            ShDmGo(list(2)).
        } else ShErr().
    } else if n >= 1 and n <= 3 and vals:length = 0 {
        set ShEng to n.
        set ShLoaded to false.
    } else if n = 10 and vals:length = 4 {
        set ShTig to ShT0 + abs(vals[0]) * 86400 + abs(vals[1]) * 3600 + abs(vals[2]) * 60 + abs(vals[3]).
        set ShLoaded to false.
    } else if n >= 19 and n <= 21 and vals:length > 0 and n + vals:length <= 22 {
        local i is 0.
        until i >= vals:length {
            set ShDv[n - 19 + i] to vals[i].
            set i to i + 1.
        }
        set ShLoaded to false.
    } else if n = 22 and vals:length = 0 {
        ShLoad().
    } else if n = 23 and vals:length = 0 and ShLoaded {
        set ShTimer to true.
    } else if n = 50 and vals:length = 0 and ShMM = 301 {
        set ShEnDay to not ShEnDay.
        ShEnPlan().
        if ShMsg = "" set ShMsg to choose "DAY LDG" if ShEnDay else "DAY/NIGHT LDG".
    } else if n = 51 and vals:length = 0 and ShMM = 202 {
        ShTgNode().
    } else if n = 27 and ShMM = 301 {
        set ShMsg to "OPS 302 REQD".
    } else if n = 27 and vals:length = 0 and ShLoaded {
        set ShMnvr to not ShMnvr.
        if ShMnvr {
            sas off.
            rcs on.
            set ShSteer to ship:facing.
            lock steering to ShSteer.
        } else {
            unlock steering.
            sas on.
        }
    } else {
        ShErr().
    }
}

function ShExec {
    if ShMM = 101 and not ShCounting {
        ShAim().
        set ShCounting to true.
        set ShT0 to time:seconds + ShCount.
        set ShT0Set to true.
        if exists("0:/shuttle.log") deletepath("0:/shuttle.log").
        ShLog("COUNT incl " + ShIncl + " ap " + ShAp + " pe " + ShPe + " az " + round(ShAz, 2) + " mass " + round(ship:mass, 1)).
        return.
    }
    if ShMM = 301 {
        set ShMsg to "OPS 302 REQD".
        return.
    }
    if (ShMM = 105 or ShMM = 202 or ShMM = 302) and ShLoaded and ShMnvr and not ShBurn and ShTig - time:seconds <= ShDotGo {
        set ShGo to true.
        return.
    }
    ShErr().
}

function ShAim {
    ShTarget(body:radius, body:mu).
    set ShAz to ShAzRel(ship:latitude, vdot(ship:velocity:orbit - ship:velocity:surface, heading(90, 0):vector), false).
}

function ShStage {
    parameter pn.
    local ps is ship:partsnamed(pn).
    if ps:length = 0 {
        ShLog("NO PART " + pn).
        set ShMsg to "NO " + pn.
        return.
    }
    local st is ps[0]:stage.
    until stage:number <= st {
        wait until stage:ready.
        local n0 is stage:number.
        stage.
        local tw is time:seconds + 2.
        wait until stage:number < n0 or time:seconds > tw.
    }
    ShLog("STAGE " + pn + " -> " + stage:number).
}

function ShEngs {
    parameter pn.
    local ff is 0.
    local md is 0.
    local th is 0.
    local ct is V(0, 0, 0).
    local k is 0.
    for en in ship:partsnamed(pn) {
        if en:ignition and not en:flameout {
            local a is en:availablethrust.
            set ff to ff + a.
            if en:isp > 0 set md to md + a / (en:isp * ShG0).
            set th to th + en:thrust.
            set ct to ct + en:position.
            set k to k + 1.
        }
    }
    if k = 0 or md <= 0 return list(0, 1, 0, V(0, 0, 0)).
    return list(ff, ff / md, th, ct / k).
}

function ShPoint {
    parameter u, ct.
    local tv is (ship:position - ct):normalized.
    local fd is ShBodyDir(u, -up:vector, vdot(tv, ship:facing:forevector), vdot(tv, ship:facing:topvector)).
    return lookdirup(fd[0], fd[1]).
}

function ShLh {
    for rs in ship:resources {
        if rs:name = "LqdHydrogen" return rs:amount.
    }
    return 0.
}

function ShAscLog {
    parameter tx.
    if time:seconds < ShLogNext return.
    set ShLogNext to time:seconds + 1.
    local vs is ship:velocity:surface.
    ShLog(tx + " alt " + round(ship:altitude) + " vs " + round(vs:mag, 1) + " vv " + round(ship:verticalspeed, 1) + " q " + round(ship:q * 101.325, 2) +
          " pit " + round(90 - vang(up:vector, ship:facing:forevector), 1) + " err " + round(vang(ShSteer:forevector, ship:facing:forevector), 1) + " rol " + round(vang(ShSteer:topvector, ship:facing:topvector), 1) +
          " aoa " + round(vang(vs, ship:facing:forevector), 1) + " thr " + round(ShThr, 2) + " ap " + round(apoapsis) + " pe " + round(periapsis) +
          " inc " + round(ship:orbit:inclination, 3) + " m " + round(ship:mass, 2) + " lh " + round(ShLh() / ShLh0, 3)).
}

function ShPh101 {
    if not ShCounting return.
    local tt is time:seconds - ShT0.
    if tt >= -ShMainLead and not ShLit {
        set ShLit to true.
        set ShLh0 to max(1, ShLh()).
        set ShThr to 1.
        lock throttle to ShThr.
        for en in ship:partsnamed(ShPnMain) en:activate().
    }
    if tt >= 0 {
        local e is ShEngs(ShPnMain).
        if e[0] <= 0 or e[2] < 0.85 * e[0] {
            ShLog("HOLD thrust " + round(e[2]) + " of " + round(e[0])).
            ShHold().
            set ShMsg to "MPS THRUST LOW".
            return.
        }
        set ShAlt0 to ship:altitude.
        set ShSteer to lookdirup(up:vector, ship:facing:topvector).
        sas off.
        lock steering to ShSteer.
        ShStage(ShPnSrb).
        set ShSrbPeak to 0.
        set ShGLim to false.
        set ShRollT0 to 0.
        set ShMM to 102.
    }
}

function ShRollDir {
    parameter pit.
    local dd is heading(ShAz, 0):vector.
    local ss is heading(ShAz + 90, 0):vector.
    if ShRollT0 = 0 {
        set ShRollT0 to time:seconds.
        local tp is ship:facing:topvector.
        set ShRollA to arctan2(vdot(tp, ss), vdot(tp, dd)).
        ShLog("ROLL PROGRAM " + round(ShRollA, 1) + " deg").
    }
    local kr is 1.
    if abs(ShRollA) > 1 set kr to ShClamp((time:seconds - ShRollT0) / max(5, 1.5 * abs(ShRollA) / ShRollMax), 0, 1).
    local bb is ShRollA * (1 - kr ^ 2 * (3 - 2 * kr)).
    local uu is up:vector.
    return lookdirup(uu * sin(pit) + dd * cos(pit), (dd * sin(pit) - uu * cos(pit)) * cos(bb) + ss * sin(bb)).
}

function ShPh102 {
    local vl is ship:velocity:surface:mag.
    if ship:altitude - ShAlt0 >= ShTowerH set ShSteer to ShRollDir(ShPitch(vl)).
    set ShThr to ShAtmoThr(ship:q * 101.325).
    local st is 0.
    for en in ship:partsnamed(ShPnSrb) set st to st + en:thrust.
    set ShSrbPeak to max(ShSrbPeak, st).
    if vl > 800 and (st + ShEngs(ShPnMain)[2]) / ship:mass > ShMaxG * ShG0 set ShGLim to true.
    if ShGLim set ShThr to ShQThr.
    ShAscLog("SRB " + round(st)).
    if time:seconds - ShT0 > 20 and st < 0.03 * ShSrbPeak {
        ShStage(ShPnSrbSep).
        set ShSepT to time:seconds + ShSepH.
        set ShSteer to ship:facing.
        local nn is heading(0, 0):vector.
        local ee is heading(90, 0):vector.
        set ShN to ShInert(ShPlane(nn, ee, ship:latitude, vdot(ship:velocity:orbit, nn) < 0)).
        set ShMM to 103.
    }
}

function ShInert {
    parameter vec.
    local nx is (latlng(90, 0):position - body:position):normalized.
    local xx is vxcl(nx, solarprimevector):normalized.
    return V(vdot(vec, xx), vdot(vec, vcrs(nx, xx)), vdot(vec, nx)).
}

function ShRaw {
    parameter c.
    local nx is (latlng(90, 0):position - body:position):normalized.
    local xx is vxcl(nx, solarprimevector):normalized.
    return (xx * c:x + vcrs(nx, xx) * c:y + nx * c:z):normalized.
}

function ShSepSt {
    parameter tg.
    if ShSepT = 0 return tg.
    local dt is time:seconds - ShSepT.
    if dt <= 0 return ShSteer.
    set ShSepT to time:seconds.
    local a is max(vang(ShSteer:forevector, tg:forevector), vang(ShSteer:topvector, tg:topvector)).
    local k is ShSepR * dt / max(0.01, a).
    if k >= 1 {
        set ShSepT to 0.
        ShLog("SEP TURN END").
        return tg.
    }
    return lookdirup(ShSteer:forevector * (1 - k) + tg:forevector * k, ShSteer:topvector * (1 - k) + tg:topvector * k).
}

function ShPh103 {
    local e is ShEngs(ShPnMain).
    if e[0] <= 0 or ShLh() < 0.004 * ShLh0 {
        ShLog("ET EMPTY").
        set ShMsg to "ET EMPTY".
        ShMecoDo().
        return.
    }
    local u is ShPeg(time:seconds, body:mu, ship:position - body:position, ship:velocity:orbit, ShRaw(ShN), ship:mass, e[0], e[1]).
    set ShThr to ShThrCmd.
    set ShSteer to ShSepSt(ShPoint(u, e[3])).
    ShAscLog("PEG tgo " + round(ShTgo, 1) + " fr " + round(ShFr, 3) + " vn " + round(ShVn, 1)).
    if not ShMeco and ShTgo < 1.5 {
        local tw is time:seconds + 6.
        until ShMeco or time:seconds > tw {
            local vv is ship:velocity:orbit.
            local ac is ShThr * e[0] / ship:mass.
            if vv:sqrmagnitude / 2 + vv:mag * ac * 0.02 - body:mu / (ship:position - body:position):mag >= ShEnT set ShMeco to true.
            else wait 0.
        }
    }
    if ShMeco ShMecoDo().
}

function ShMecoDo {
    set ShThr to 0.
    for en in ship:partsnamed(ShPnMain) en:shutdown().
    ShLog("MECO alt " + round(ship:altitude) + " ap " + round(apoapsis) + " pe " + round(periapsis) + " inc " + round(ship:orbit:inclination, 3)).
    set ShMM to 104.
    set ShPrevT to time:seconds.
    rcs on.
    set ShSteer to ship:facing.
}

function ShPh104 {
    local dt is time:seconds - ShPrevT.
    if ship:partsnamed(ShPnEtSep):length > 0 and dt > ShEtWait {
        ShStage(ShPnEtSep).
        set ShPrevT to time:seconds.
        set ship:control:top to 1.
        return.
    }
    if ship:partsnamed(ShPnEtSep):length = 0 and dt > 6 {
        set ship:control:top to 0.
    }
    if ship:partsnamed(ShPnEtSep):length = 0 and dt > 10 {
        set ship:control:neutralize to true.
        set ShTig to time:seconds + eta:apoapsis.
        local ra is body:radius + apoapsis.
        local hp is min(ShPe, apoapsis).
        set ShDv to list(round(sqrt(body:mu * (2 / ra - 2 / (ra + body:radius + hp))) - sqrt(body:mu * (2 / ra - 1 / ship:orbit:semimajoraxis)), 1), 0, 0).
        local ge is ShOmsGeo().
        if ge[0] > 0 {
            local dvv is ShDvVec(ShTig).
            set ShTig to max(time:seconds + 60, ShTig - dvv:mag * ship:mass / ge[0] / 2).
            local ax is ShLvlh(ShTig).
            set ShDv to list(round(vdot(dvv, ax[0]), 1), round(vdot(dvv, ax[1]), 1), round(vdot(dvv, ax[2]), 1)).
        }
        set ShMM to 105.
        ShLoad().
        ShLog("OMS2 dv " + ShDv[0] + " in " + round(ShTig - time:seconds)).
    }
}

function ShLvlh {
    parameter t.
    local rr is (positionat(ship, t) - body:position):normalized.
    local vl is velocityat(ship, t):orbit.
    local x is vxcl(rr, vl):normalized.
    return list(x, vxcl(x, vcrs(rr, x)):normalized, -rr).
}

function ShDvVec {
    parameter t.
    local a is ShLvlh(t).
    return a[0] * ShDv[0] + a[1] * ShDv[1] + a[2] * ShDv[2].
}

function ShLoad {
    if ShTig < time:seconds + 5 or abs(ShDv[0]) + abs(ShDv[1]) + abs(ShDv[2]) < 0.1 {
        ShErr().
        return.
    }
    local rr is positionat(ship, ShTig) - body:position.
    local vl is velocityat(ship, ShTig):orbit + ShDvVec(ShTig).
    local en is vl:sqrmagnitude / 2 - body:mu / rr:mag.
    if en >= 0 {
        ShErr().
        return.
    }
    local sma is -body:mu / 2 / en.
    local h2 is vcrs(rr, vl):sqrmagnitude.
    local ec is sqrt(max(0, 1 - h2 / (body:mu * sma))).
    set ShHaT to sma * (1 + ec) - body:radius.
    set ShHpT to sma * (1 - ec) - body:radius.
    set ShVgo to ShDvVec(ShTig).
    set ShLoaded to true.
    set ShGo to false.
}

function ShOmsOn {
    local ps is ship:partsnamed(ShPnOms).
    for en in ps {
        local sd is vdot(en:position - ship:position, ship:facing:starvector).
        if ShEng = 1 or (ShEng = 2 and sd < 0) or (ShEng = 3 and sd >= 0) en:activate().
    }
}

function ShOmsGeo {
    local ct is V(0, 0, 0).
    local k is 0.
    local ff is 0.
    for en in ship:partsnamed(ShPnOms) {
        local sd is vdot(en:position - ship:position, ship:facing:starvector).
        if ShEng = 1 or (ShEng = 2 and sd < 0) or (ShEng = 3 and sd >= 0) {
            set ct to ct + en:position.
            set ff to ff + en:possiblethrust.
            set k to k + 1.
        }
    }
    if k = 0 return list(0, V(0, 0, 0)).
    return list(ff, ct / k).
}

function ShPhMnvr {
    if not ShLoaded return.
    local g is ShOmsGeo().
    if g[0] <= 0 return.
    if not ShBurn {
        local t is max(time:seconds, ShTig).
        set ShVgo to ShDvVec(t).
        if ShMnvr set ShSteer to ShPoint(ShVgo:normalized, g[1]).
        if ShGo and time:seconds >= ShTig {
            set ShBurn to true.
            set ShPrevT to time:seconds.
            set ShPrevV to ship:velocity:orbit.
            ShOmsOn().
            lock throttle to ShThr.
            set ShThr to 1.
            if ShNdLd and hasnode remove nextnode.
            set ShNdLd to false.
            ShLog("OMS IGN vgo " + round(ShVgo:mag, 1)).
        } else if time:seconds > ShTig + 60 {
            set ShLoaded to false.
            set ShGo to false.
            set ShMsg to "TIG PASSED".
        }
        return.
    }
    local e is ShEngs(ShPnOms).
    local dt is time:seconds - ShPrevT.
    set ShPrevT to time:seconds.
    local tv is (ship:position - g[1]):normalized.
    local vo is ship:velocity:orbit.
    if ship:altitude > 90000 set ShVgo to ShVgo - (vo - ShPrevV - body:position:normalized * (body:mu / body:position:sqrmagnitude * dt)).
    else set ShVgo to ShVgo - tv * (e[2] / ship:mass * dt).
    set ShPrevV to vo.
    if ShMM = 302 and ShVgo:mag < 10 set ShVgo to ShEnTrim(ShVgo).
    local lft is vdot(ShVgo, tv).
    if ShVgo:mag > 2 set ShSteer to ShPoint(ShVgo:normalized, g[1]).
    set ShThr to ShClamp(lft / (g[0] / ship:mass), 0.05, 1).
    if lft <= 0.05 or (e[0] <= 0 and dt > 0 and time:seconds > ShTig + 5) {
        set ShThr to 0.
        for en in ship:partsnamed(ShPnOms) en:shutdown().
        set ShBurn to false.
        set ShGo to false.
        set ShLoaded to false.
        set ShMnvr to false.
        set ShDv to list(0, 0, 0).
        unlock throttle.
        unlock steering.
        if ShMM <> 302 ShPrograde().
        ShLog("OMS CUTOFF ap " + round(apoapsis) + " pe " + round(periapsis) + " inc " + round(ship:orbit:inclination, 3) + (choose " trim " + round(ShEnTrm, 2) + " rng " + round(ShEnFly(time:seconds, -body:position, ship:velocity:orbit)[1]) if ShMM = 302 else "")).
        if ShMM = 105 set ShMM to 106.
        if ShMM = 302 set ShMM to 303.
    }
}

function ShNomD {
    parameter x.
    local n is ShN2V:length - 1.
    if x >= ShN2V[n] return ShN2D[n].
    local i is 1.
    until x < ShN2V[i] {
        set i to i + 1.
    }
    return ShN2D[i - 1] + (ShN2D[i] - ShN2D[i - 1]) * max(0, (x - ShN2V[i - 1]) / (ShN2V[i] - ShN2V[i - 1])).
}

function ShP1 {
    parameter k, x, h.
    ShMove(k, x < 1600 and h < 38000, 8.3 + max(0, x) / 1450 * 37, 24 - max(0, h) / 34000 * 20.3).
}

function ShP2 {
    parameter k, x, h.
    ShMove(k, x < 3950 and h > 25000 and h < 160000, 10.5 + max(0, x - 1550) / 2350 * 39.5, 22 - (h - 30000) / 70000 * 10.7).
}

function ShErrs {
    local f is ship:facing.
    local s is ShSteer:forevector.
    local e is list(arctan2(vdot(ShSteer:topvector, f:starvector), vdot(ShSteer:topvector, f:topvector)),
                    arctan2(vdot(s, f:topvector), vdot(s, f:forevector)), arctan2(vdot(s, f:starvector), vdot(s, f:forevector))).
    local rr is choose "R" if e[0] >= 0 else "L".
    local rt is choose rr + " >>" if abs(e[0]) >= 100 else rr + Sh2(round(abs(e[0]))).
    return list("R " + rt, "P " + (choose "U" if e[1] >= 0 else "D") + Sh2(round(min(99, abs(e[1])))), "Y " + (choose "R" if e[2] >= 0 else "L") + Sh2(round(min(99, abs(e[2]))))).
}

function ShHead {
    parameter t.
    local a is ShPut(ShPut(ShPut("", 1, ShMM + "1/"), 18, t), 35, choose "5" if ShMM <= 103 else "1").
    ShSet(1, ShPut(a, 39, ShClock(ShMet()))).
}

function ShDrawT1 {
    ShHead(choose "LAUNCH TRAJ 1" if ShMM = 101 else "ASCENT TRAJ 1").
    ShSet(2, ShPut(ShPut("", 35, "BFS"), 39, ShClock(choose ShT0 - time:seconds if ShCounting and ShMM = 101 else 0))).
    local vl is ship:velocity:surface:mag.
    local fl is ShMM = 102.
    local b is ShEngs(ShPnSrb).
    ShSet(7, choose "       PC<50" if fl and ShSrbPeak > 0 and time:seconds - ShT0 > 20 and b[2] < 0.1 * ShSrbPeak else "").
    ShSet(8, "       T " + ShPadL(round(100 * ShThr), 3)).
    if fl {
        local er is ShErrs().
        ShSet(10, "       " + er[0]).
        ShSet(11, "       " + er[1]).
        ShSet(12, "       " + er[2]).
        local e is ShEngs(ShPnMain).
        local uu is up:vector.
        local a is ship:facing:forevector * ((e[2] + b[2]) / ship:mass) - uu * (body:mu / (body:radius + ship:altitude) ^ 2).
        local vf is ship:velocity:surface + a * 20.
        ShP1("ship", vl, ship:altitude).
        ShP1("p1", vf:mag, ship:altitude + ship:verticalspeed * 20 + vdot(a, uu) * 200).
    }
    ShMove("l1", true, 4.8, 21 - ShClamp(sqrt(2 * ship:q * 101325 / 1.225) * 1.94384, 0, 600) / 600 * 15.5).
    ShSet(19, choose "                          TGT ORBIT" if ShMM = 101 else "").
    ShSet(20, choose "                          10 INCL " + ShPadL(ShFix(ShIncl, 2), 6) if ShMM = 101 else "").
    ShSet(21, choose "                          11 HA   " + ShPadL(ShFix(ShAp / 1000, 0), 6) if ShMM = 101 else "").
    ShSet(22, choose "                          12 HP   " + ShPadL(ShFix(ShPe / 1000, 0), 6) if ShMM = 101 else "").
    ShSet(24, choose "                          EXEC TO LAUNCH" if ShMM = 101 and not ShCounting else "").
}

function ShDrawT2 {
    ShHead("ASCENT TRAJ 2").
    ShSet(2, ShPut(ShPut("", 35, "BFS"), 39, ShClock(0))).
    local vi is ship:velocity:orbit:mag.
    local co is sqrt(2 * (ShEnT + body:mu / ShRT)).
    ShSet(5, "         " + ShFix((co - 565) / 1000, 1) + "                                    " + ShFix((co + 435) / 1000, 1)).
    ShMove("vi", true, 10.44 + ShClamp((vi - co + 565) / 1000, 0, 1) * 39, 3.1).
    ShSet(8, "       H " + ShPadL(round(ship:verticalspeed), 4)).
    local er is ShErrs().
    ShSet(10, "       " + er[0]).
    ShSet(11, "       " + er[1]).
    ShSet(12, "       " + er[2]).
    local tm is "  :  ".
    if ShPegOn {
        local x is floor(max(0, time:seconds - ShT0 + ShTgo)).
        set tm to Sh2(floor(x / 60)) + ":" + Sh2(mod(x, 60)).
    }
    ShSet(15, "                                    T      " + ShPadL(round(100 * ShThr), 3)).
    ShSet(16, "                                    TMECO " + tm).
    ShSet(17, "                                    PRPLT  " + ShPadL(round(100 * ShLh() / ShLh0), 3)).
    local uu is up:vector.
    local e is ShEngs(ShPnMain).
    local ac is e[2] / ship:mass.
    local a is ship:facing:forevector * ac - uu * (body:mu / (body:radius + ship:altitude) ^ 2 - vxcl(uu, ship:velocity:orbit):sqrmagnitude / (body:radius + ship:altitude)).
    if e[2] > 0 set a to a + ((ship:position - e[3]):normalized - ship:facing:forevector) * ac.
    local ah is vxcl(uu, a):mag.
    ShP2("ship", vi, ship:altitude).
    ShP2("p1", vi + ah * 30, ship:altitude + ship:verticalspeed * 30 + vdot(a, uu) * 450).
    ShP2("p2", vi + ah * 60, ship:altitude + ship:verticalspeed * 60 + vdot(a, uu) * 1800).
    ShMove("l1", true, 6.3, 13.5 - ShClamp(ship:verticalspeed - ShNomD(vi), -100, 100) / 100 * 9.6).
    ShMove("l2", true, 33.3, 23.1 - ShClamp(ac / ShG0 - 1, 0, 2) / 2 * 8.6).
}

function ShDrawMnvr {
    ShHead(choose "OMS 1 MNVR EXEC" if ShMM = 104 else choose "OMS 2 MNVR EXEC" if ShMM = 105 else choose "OMS 2 MNVR COAST" if ShMM = 106 else choose "ORBIT MNVR COAST" if ShMM = 201 else choose "DEORB MNVR EXEC" if ShMM = 302 else choose "DEORB MNVR COAST" if ShMM > 300 else "ORBIT MNVR EXEC").
    local ti is ShTig - time:seconds.
    ShSet(2, ShPut(" OMS BOTH 1" + (choose "*" if ShEng = 1 else " "), 39, ShClock(choose ti if ShTimer or ShLoaded else 0))).
    ShSet(3, "        L 2" + (choose "*" if ShEng = 2 else " ") + "         BURN ATT" + (choose "        EXEC" if ShLoaded and ShMnvr and not ShGo and ti <= ShDotGo else "")).
    local vm is choose ShVgo:mag if ShLoaded else 0.
    local dt is sqrt(ShDv[0] ^ 2 + ShDv[1] ^ 2 + ShDv[2] ^ 2).
    local at is list("___", "___", "___").
    if ShLoaded {
        local f is ShSteer:forevector.
        set at to list("180", ShPadL(round(mod(90 - vang(up:vector, f) + 360, 360)), 3), ShPadL(round(mod(arctan2(vdot(f, heading(90, 0):vector), vdot(f, heading(0, 0):vector)) + 360, 360)), 3)).
    }
    ShSet(4, "        R 3" + (choose "*" if ShEng = 3 else " ") + "          24 R " + at[0] + "       ΔVTOT " + ShPadL(ShFix(dt, 1), 8)).
    local ff is 60.
    if ShEng <> 1 set ff to 30.
    local tg is round(vm * ship:mass / ff).
    ShSet(5, " RCS SEL  4           25 P " + at[1] + "       TGO   " + ShPadL(floor(tg / 60) + ":" + Sh2(mod(tg, 60)), 8)).
    ShSet(6, " 5 TV ROLL 180        26 Y " + at[2]).
    local g is list(0, 0, 0).
    if ShLoaded {
        local fr is ShLvlh(time:seconds).
        if not ShBurn set fr to ShLvlh(max(time:seconds, ShTig)).
        set g to list(vdot(ShVgo, fr[0]), vdot(ShVgo, fr[1]), vdot(ShVgo, fr[2])).
    }
    ShSet(7, " TRIM LOAD          MNVR 27" + (choose "*" if ShMnvr else " ") + "        VGO X  " + ShSgn(g[0], 7, 2)).
    ShSet(8, "  6 P                                   Y  " + ShSgn(g[1], 7, 2)).
    if ShMM > 300 ShSpEntry().
    ShSet(9, "  7 LY              REI" + ShPadL(choose round(ShSpEi[1] / 1000) if ShMM > 300 and ShSpEi[2] > 0 else "", 6) + "           Z  " + ShSgn(g[2], 7, 2)).
    local tx is "TFF" + (choose ShSpMs(ShSpEi[2] - time:seconds) if ShSpEi[2] > 0 else "").
    if ShMM < 300 set tx to choose "TTC" if apoapsis - periapsis < 9000 else choose "TTA" + ShSpMs(eta:apoapsis) if eta:apoapsis < eta:periapsis else "TTP" + ShSpMs(eta:periapsis).
    ShSet(10, "  8 RY              " + tx).
    local gm is list(0, 0, 0, 0).
    for en in ship:partsnamed(ShPnOms) {
        if en:hasgimbal {
            local ix is choose 0 if vdot(en:position - ship:position, ship:facing:starvector) < 0 else 1.
            set gm[ix] to en:gimbal:pitchangle.
            set gm[ix + 2] to en:gimbal:yawangle.
        }
    }
    ShSet(11, " 9 WT  " + ShPadL(round(ship:mass * 1000), 6) + "            GMBL           HA     HP").
    ShSet(12, "10 TIG                  L     R     TGT " + ShPadL(choose round(ShHaT / 1000) if ShLoaded else "___", 4) + "  " + (choose ShSgn(round(ShHpT / 1000), 4, 0) if ShLoaded else " ____")).
    local tt is "___/__:__:__".
    if ShTig > 0 set tt to ShClock(ShTig - ShT0).
    ShSet(13, "   " + tt + "     P " + ShSgn(gm[0], 4, 1) + " " + ShSgn(gm[1], 4, 1) + "   CUR " + ShPadL(round(apoapsis / 1000), 4) + "  " + ShSgn(round(periapsis / 1000), 4, 0)).
    ShSet(14, "TGT PEG 4           Y " + ShSgn(gm[2], 4, 1) + " " + ShSgn(gm[3], 4, 1)).
    ShSet(15, " 14 C1      _____").
    ShSet(16, " 15 C2     _.____   PRI 28*  29*   35 ABORT TGT").
    ShSet(17, " 16 HT    ___.___   SEC 30   31").
    ShSet(18, " 17 θT    ___.___   OFF 32   33      FWD RCS").
    ShSet(19, " 18 PRPLT   _____                      ARM   36" + (choose "*" if ShMM > 300 and ShDmA else "")).
    ShSet(20, "TGT PEG 7           GMBL CK  34        DUMP  37" + (choose "*" if ShDmT[2] >= 0 else "")).
    ShSet(21, " 19 ΔVX " + ShSgn(ShDv[0], 8, 1) + "                      OFF   38").
    ShSet(22, " 20 ΔVY " + ShSgn(ShDv[1], 8, 1) + "                    SURF DRIVE").
    ShSet(23, " 21 ΔVZ " + ShSgn(ShDv[2], 8, 1) + "                      ON    39").
    ShSet(24, (choose "    " if ShLoaded else "LOAD") + "  22/TIMER 23                      OFF   40").
}

function ShDraw {
    if time:seconds < ShGuiNext return.
    set ShGuiNext to time:seconds + 0.25.
    set ShDrI to choose 3 - ShDrI if ShCrOn else 1.
    ShCrt(ShDrI).
    if ShCr = 2 ShCrAuto().
    ShDrawC().
    ShCrt(ShFoc).
    ShCsLt().
}

function ShDrawC {
    local bg is choose "mon_traj1" if ShMM <= 102 else choose "mon_traj2" if ShMM = 103 else choose "mon_vs" + (choose 1 if ShTaR > 17000 else 2) if ShMM = 305 else choose "mon_ent" + ShEnPage() if ShMM >= 304 else "mon_mnvr".
    if ShSpec > 0 set bg to "mon_s" + ShSpec.
    if ShMedPg <> "" set bg to "mon_" + ShMedPg.
    if bg <> ShMonBg {
        set ShMonBg to bg.
        set ShMon:style:bg to ShIm + "" + bg.
        local i is 1.
        until i > 26 {
            ShSet(i, "").
            set i to i + 1.
        }
        for k in ShMk:keys {
            if k = "hac" ShHac(false, 0, 0, 1).
            else ShMove(k, false, 0, 0).
        }
    }
    ShMedLog().
    if ShMM >= 304 or ShSpec > 0 or ShMedPg <> "" ShAccel().
    if ShMedPg <> "" ShDrawMed().
    else if ShSpec > 0 ShDrawSpec().
    else if ShMM <= 102 ShDrawT1().
    else if ShMM = 103 ShDrawT2().
    else if ShMM = 305 ShDrawTaem().
    else if ShMM >= 304 ShDrawEnt().
    else ShDrawMnvr().
    ShSet(25, ShPut(ShMsg, 48, "(01)")).
    ShSet(26, choose ShPadText() if ShCr = ShFoc else "").
}

if config:ipu < 1000 set config:ipu to 1000.
set ShIncl to max(ShIncl, ceiling(abs(ship:latitude) * 10) / 10).
if ship:partsnamed(ShPnSrb):length = 0 {
    set ShMM to 201.
    set ShT0 to time:seconds - missiontime.
    set ShT0Set to true.
}
if ShMM = 101 {
    set ShLh0 to max(1, ShLh()).
    ShAim().
}
ShCrLoad().
set ShCtx[1] to list(list(), list(), lexicon(), 0, "", 0, "", "main", 0, "main", "").
set ShCtx[2] to list(list(), list(), lexicon(), 0, "", 0, "pfd", "flt", 0, "flt", "").
ShCrGet(1).
ShGuiMake().
until ShQuit {
    until ShKeys:length = 0 ShKey(ShKeys:pop()).
    if ShMM = 101 ShPh101().
    else if ShMM = 102 ShPh102().
    else if ShMM = 103 ShPh103().
    else if ShMM = 104 ShPh104().
    else if ShMM = 105 or ShMM = 202 or ShMM = 302 ShPhMnvr().
    else if ShMM = 304 ShPhEnt().
    else if ShMM = 305 ShPhTaem().
    if ShMM = 303 and altitude < 100000 and not ShBurn {
        set ShEnTm to 0.
        set ShMM to 304.
    }
    ShDmRun().
    ShDraw().
    wait 0.
}
if ShDmG ShDmStop().
unlock steering.
unlock throttle.
ShGui:hide().
ShGui:dispose().
ShGui2:hide().
ShGui2:dispose().
