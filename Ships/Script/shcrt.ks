@lazyglobal off.

global ShScl is 1.
global ShIm is "shuttle_img/".
global ShCrOn is true.
global ShCr is 1.
global ShFoc is 1.
global ShDrI is 1.
global ShC2Au is true.
global ShCtx is list(0, list(), list()).
global ShGui2 is 0.
global ShCsP is false.
global ShCsR is false.
global ShCsB is false.
global ShCsBt is list().
global ShCsSt is list().

function ShCrSave {
    if exists("0:/shscr.json") deletepath("0:/shscr.json").
    writejson(list(ShScl, ShCrOn), "0:/shscr.json").
}

function ShCrIm {
    set ShIm to choose "shuttle_img/" if ShScl > 0.9 else "shuttle_img7/".
}

function ShCrLoad {
    if not exists("0:/shscr.json") return.
    local a is readjson("0:/shscr.json").
    set ShScl to a[0].
    ShCrIm().
    set ShCrOn to a[1].
}

function ShCrPut {
    set ShCtx[ShCr] to list(ShRow, ShRowT, ShMk, ShMon, ShMonBg, ShSpec, ShMedPg, ShMedMn, ShMedBox, ShMedBg, ShHsL).
}

function ShCrGet {
    parameter n.
    local a is ShCtx[n].
    set ShRow to a[0].
    set ShRowT to a[1].
    set ShMk to a[2].
    set ShMon to a[3].
    set ShMonBg to a[4].
    set ShSpec to a[5].
    set ShMedPg to a[6].
    set ShMedMn to a[7].
    set ShMedBox to a[8].
    set ShMedBg to a[9].
    set ShHsL to a[10].
    set ShCr to n.
}

function ShCrt {
    parameter n.
    if n = ShCr return.
    ShCrPut().
    ShCrGet(n).
}

function ShCrSel {
    parameter n.
    if n = 2 and not ShCrOn return.
    set ShFoc to n.
    ShCrt(n).
}

function ShCrShow {
    if ShCrOn ShGui2:show().
    else {
        ShCrSel(1).
        ShGui2:hide().
    }
    ShCrSave().
}

function ShCrKey {
    parameter k.
    local c is choose 1 if k[0] = "M" else 2.
    local b is k[1]:tonumber(0).
    ShCrt(c).
    if c = 2 set ShC2Au to false.
    if ShMedMn = "main" and b = 0 {
        set ShScl to choose 0.7 if ShScl > 0.9 else 1.
        ShCrIm().
        ShCrSave().
        ShGuiMake().
    } else if ShMedMn = "main" and b = 5 {
        set ShCrOn to not ShCrOn.
        ShCrShow().
    } else ShMedKey("M" + b).
    ShCrt(ShFoc).
}

function ShCrAuto {
    if ShC2Au and ShMM >= 304 {
        set ShC2Au to false.
        set ShSpec to 50.
        set ShMedPg to "".
        set ShMedMn to "main".
        ShMedMb().
    }
}

function ShGuiMake {
    local x1 is 20.
    local y1 is 80.
    local x2 is -45.
    local y2 is 80.
    if ShGui2 <> 0 {
        set x1 to ShGui:x.
        set y1 to ShGui:y.
        set y2 to ShGui2:y.
        ShGui:dispose().
        ShGui2:dispose().
    }
    set ShGui to gui(round(863 * ShScl)).
    set ShGui2 to gui(round(722 * ShScl)).
    ShCrPut().
    local cr is ShCr.
    for n in list(2, 1) {
        ShCrGet(n).
        local gw is choose ShGui if n = 1 else ShGui2.
        set gw:x to choose x1 if n = 1 else x2.
        set gw:y to choose y1 if n = 1 else y2.
        ShGuiInit(gw, n).
        ShCrPut().
    }
    ShCrGet(cr).
    ShGui:show().
    ShCrShow().
}

function ShCsPanel {
    parameter top.
    local p is ShPanel(top, 140, "dap").
    set ShCsBt to list().
    set ShCsSt to list().
    p:addspacing(round(122 * ShScl)).
    for i in range(0, 4) {
        local rw is ShZero(p:addhlayout()).
        rw:addspacing(round(14 * ShScl)).
        for j in range(0, 2) {
            local b is ShZero(rw:addbutton("")).
            set b:style:width to round(54 * ShScl).
            set b:style:height to round(54 * ShScl).
            set b:style:border:h to 0.
            set b:style:border:v to 0.
            local kd is "D" + (i * 2 + j).
            set b:onclick to {
                ShKeys:push(kd).
            }.
            ShCsBt:add(b).
            ShCsSt:add(-1).
            rw:addspacing(round(4 * ShScl)).
        }
        p:addspacing(round(76 * ShScl)).
    }
    ShCsLt().
}

function ShCsLt {
    local s is list(not ShCsP, ShCsP, not ShCsR, ShCsR, not ShCsB, ShCsB, ShFoc = 1, ShFoc = 2).
    for i in range(0, ShCsBt:length) {
        local lt is choose 1 if s[i] else 0.
        if ShCsSt[i] <> lt {
            set ShCsSt[i] to lt.
            local im is ShIm + "c_" + (choose "crt" + (i - 5) if i > 5 else choose "auto" if mod(i, 2) = 0 else choose "man" if i = 5 else "css") + (choose "_1" if s[i] else "_0").
            local b is ShCsBt[i].
            for st in list(b:style:normal, b:style:on, b:style:focused, b:style:focused_on, b:style:hover, b:style:hover_on, b:style:active, b:style:active_on) {
                set st:bg to im.
            }
        }
    }
}

function ShCsKey {
    parameter k.
    local n is k[1]:tonumber(0).
    if n > 5 ShCrSel(n - 5).
    else if n = 0 set ShCsP to false.
    else if n = 2 set ShCsR to false.
    else if n = 4 set ShCsB to false.
    else if not ShTaOn or ShTaPh >= 5 or (n = 5 and ShMM <> 305) ShErr().
    else if n = 1 set ShCsP to true.
    else if n = 3 set ShCsR to true.
    else if not ShCsB {
        set ship:control:pilotmainthrottle to 1 - ShTaSb.
        set ShCsB to true.
    }
}

function ShCsStk {
    parameter dt.
    if ShTaPh >= 5 {
        set ShCsP to false.
        set ShCsR to false.
        set ShCsB to false.
        return.
    }
    if sas {
        sas off.
        set ShCsP to true.
        set ShCsR to true.
    }
    local sp is ship:control:pilotpitch.
    local sr is ship:control:pilotroll.
    if abs(sp) > 0.2 set ShCsP to true.
    if abs(sr) > 0.2 set ShCsR to true.
    if ShCsP {
        local lo is choose ShEnCmdA - 8 if ShMM = 304 else choose 5 if ShTaMa > 1 else 2.
        local hi is choose min(34, ShEnCmdA + 4) if ShMM = 304 else ShTaIp(ShTaAx, ShTaMa) + 3.
        set ShTaAc to ShLim(ShTaAc + sp * 5 * dt, lo, hi).
    }
    if ShCsR {
        local bm is choose 70 if ShMM = 304 else 60.
        set ShTaBc to ShLim(ShTaBc + sr * (choose 5 if ShMM = 304 else 12) * dt, -bm, bm).
    }
}
