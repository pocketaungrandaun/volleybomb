
(() => {
    window.chessAutoStop?.();
    window.chessIndicatorStop?.();
    window.chessEndStop?.();
    window.chessAssistStop?.();

    document.getElementById("assist-hide-badge")?.remove();

    const names = {
        p: "Peão",
        n: "Cavalo",
        b: "Bispo",
        r: "Torre",
        q: "Dama",
        k: "Rei"
    };

    const assetBase =
        "https://images.chesscomfiles.com/uploads/v1/images_users/tiny_mce/PedroPinhata/";

    const labels = {
        Best: [assetBase+"phpKAZWos.png", "#81b64c"],
        Excellent: [assetBase+"phpOnfDmd.png", "#94bd58"],
        Good: [assetBase+"phplIugqj.png", "#96af8b"],
        Inaccuracy: [assetBase+"phppqqBrb.png", "#e4b540"],
        Mistake: [assetBase+"phpEgRwsV.png", "#e58a35"],
        Blunder: [assetBase+"phpGZ1eLb.png", "#ca3431"]
    };

    const levels = {
        "15": "Máximo",
        "14": "Mestre",
        "12": "Profissional",
        "8": "Intermediário",
        "5": "Normal",
        "1": "Iniciante"
    };
    let depth = "12";
    let analysisVersion = 0;
    let bulletMode = false;
    let ownOnly = false;
    try { ownOnly = localStorage.getItem("chessAssistOwnOnly") === "true"; } catch {}
    try { bulletMode = localStorage.getItem("chessAssistBullet") === "true"; } catch {}
    try {
        const saved = localStorage.getItem("chessAssistDepth");
        if (Object.prototype.hasOwnProperty.call(levels,saved)) depth = saved;
    } catch {}

    let indicator = true;
    let indicatorColor = "#a855f7";
    let minimized = false;
    try {
        const saved = localStorage.getItem("chessIndicatorColor");
        if (/^#[0-9a-f]{6}$/i.test(saved || "")) indicatorColor = saved;
    } catch {}

    try {
        indicator = localStorage.getItem(
            "chessIndicatorEnabled"
        ) !== "false";
    } catch {}

    const panel = document.createElement("div");
    panel.id = "chess-assist-panel";

    panel.style.cssText = `
        position:fixed;
        bottom:20px;
        right:20px;
        width:236px;
        max-width:calc(100vw - 12px);
        box-sizing:border-box;
        background:#080808;
        color:#f2f2f2;
        border:1px solid #292929;
        border-radius:12px;
        z-index:2147483647;
        font:13px system-ui,-apple-system,Segoe UI,sans-serif;
        overflow:hidden;
        box-shadow:0 16px 38px #000b,0 1px 0 #ffffff0a inset;
        user-select:none;
    `;

    panel.innerHTML = `
        <style>
            #chess-assist-panel button,#chess-assist-panel select {font-family:inherit;}
            #chess-assist-panel button:focus-visible,#chess-assist-panel select:focus-visible {outline:2px solid #b5b5b5;outline-offset:2px;}
            #chess-assist-panel [data-header] button {width:25px;height:25px;display:grid;place-items:center;padding:0;border-radius:6px;font-size:19px;line-height:1;transition:background .15s,color .15s;}
            #chess-assist-panel [data-header] button:hover {background:#ffffff14;color:#fff;}
            #chess-assist-panel [data-close]:hover {background:#ffffff18!important;color:#fff!important;}
            #chess-assist-panel [data-tab] {transition:background .15s,color .15s,border-color .15s;}
            #chess-assist-panel [data-tab]:hover {color:#fff!important;}
            #chess-assist-panel [data-palette] button {transition:transform .12s;}
            #chess-assist-panel [data-palette] button:hover {transform:scale(1.15);}
            #chess-assist-panel [data-bullet-toggle]:hover {filter:brightness(1.15);}
        </style>
        <div data-header style="
            display:flex;
            align-items:center;
            gap:8px;
            padding:10px 11px;
            background:linear-gradient(180deg,#171717,#0e0e0e);border-bottom:1px solid #242424;
            cursor:grab;
            touch-action:none;
        ">
            <div style="width:29px;height:29px;display:grid;place-items:center;border-radius:7px;flex-shrink:0;overflow:hidden;">
                <img src="https://stockfishchess.org/images/logo/icon_128x128.png" alt="Stockfish" title="Logotipo oficial do Stockfish — Klein Maetschke" width="29" height="29" style="display:block;width:100%;height:100%;object-fit:contain;" referrerpolicy="no-referrer">
            </div>
            <div style="min-width:0;display:flex;flex-direction:column;gap:2px;">
                <span style="font-size:12px;letter-spacing:.5px;font-weight:700;color:#f2f2f2;">STOCKFISH</span>
                <span data-engine-mode style="display:inline-flex;align-items:center;gap:5px;align-self:flex-start;padding:2px 6px;border:1px solid #353535;border-radius:5px;background:#101010;color:#bdbdbd;white-space:nowrap;font-size:9px;letter-spacing:.6px;line-height:1.2;font-weight:600;">
                    <span data-engine-dot style="width:5px;height:5px;flex-shrink:0;border-radius:50%;background:#999;"></span>
                    <span data-engine-text>ENGINE READY</span>
                </span>
            </div>

            <button type="button" data-minimize title="Minimizar" aria-label="Minimizar" aria-expanded="true" style="
                margin-left:auto;
                background:none;
                border:0;
                color:#aaa;
                cursor:pointer;
                font-size:18px;
                padding:0 3px;
                line-height:1;
            ">−</button>
            <button data-close style="
                margin-left:0;
                background:none;
                border:0;
                color:#aaa;
                cursor:pointer;
                font-size:18px;
            ">×</button>
        </div>

        <div data-body style="padding:10px;max-height:calc(100vh - 56px);overflow-y:auto;box-sizing:border-box;scrollbar-width:thin;scrollbar-color:#333 #080808;">
            <div role="tablist" aria-label="Seções do painel" style="display:flex;gap:4px;padding:4px;background:#090909;border:1px solid #222222;border-radius:10px;margin-bottom:12px;">
                <button type="button" role="tab" data-tab="analysis" id="chess-assist-tab-analysis" aria-controls="chess-assist-section-analysis" style="flex:1;display:flex;align-items:center;justify-content:center;gap:5px;padding:7px 4px;border:1px solid transparent;border-radius:5px;background:none;color:#999;cursor:pointer;font:12px Arial;">
                    <svg width="13" height="13" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M3 3v18h18M7 14l4-4 4 4 6-8"/></svg>
                    Análise
                </button>
                <button type="button" role="tab" data-tab="settings" id="chess-assist-tab-settings" aria-controls="chess-assist-section-settings" style="flex:1;display:flex;align-items:center;justify-content:center;gap:5px;padding:7px 4px;border:1px solid transparent;border-radius:5px;background:none;color:#999;cursor:pointer;font:12px Arial;">
                    <svg width="13" height="13" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" aria-hidden="true"><path d="M4 6h16M4 12h16M4 18h16"/><circle cx="8" cy="6" r="2" fill="#202020"/><circle cx="16" cy="12" r="2" fill="#202020"/><circle cx="10" cy="18" r="2" fill="#202020"/></svg>
                    Ajustes
                </button>
            </div>

            <section data-section="analysis" role="tabpanel" id="chess-assist-section-analysis" aria-labelledby="chess-assist-tab-analysis">
            <div style="background:#101010;border:1px solid #242424;border-radius:10px;padding:10px;">
                <div style="color:#999;font-size:10px;letter-spacing:.7px;text-transform:uppercase;margin-bottom:8px;">Melhor jogada</div>
                <div data-hint>
                Aguardando tabuleiro...
                </div>
            </div>

            <div data-review style="
                background:#101010;
                border:1px solid #242424;
                border-radius:10px;
                margin-top:8px;
                padding:9px;
                color:#aaa;
                font-size:12px;
            ">
                Último lance: aguardando
            </div>

            <div style="
                background:#101010;
                border:1px solid #242424;
                border-radius:10px;
                margin-top:8px;
                padding:9px;
                font-size:12px;
                line-height:1.4;
            ">
                <div style="color:#999999;font-size:11px;font-weight:600;margin-bottom:6px">Lance do oponente</div>
                <div data-comment style="color:#ddd;overflow-wrap:anywhere">Aguardando lance...</div>
            </div>
            </section>

            <section data-section="settings" role="tabpanel" id="chess-assist-section-settings" aria-labelledby="chess-assist-tab-settings" style="display:none;">
            <div style="display:flex;align-items:center;gap:9px;padding:11px;margin-bottom:8px;border:1px solid #242424;border-radius:10px;background:#101010;">
                <div style="width:29px;height:29px;border-radius:8px;display:grid;place-items:center;background:#1b1b1b;color:#dedede;flex-shrink:0;"><svg width="17" height="17" viewBox="0 0 24 24" fill="currentColor" aria-hidden="true"><path d="M13 2 3 14h8l-1 8 11-13h-8l1-7z"/></svg></div>
                <div style="flex:1;min-width:0;"><div style="font-size:12px;font-weight:650;">Modo Bullet</div><div style="font-size:10px;color:#999999;margin-top:3px;">Análise rápida</div></div>
                <button type="button" data-bullet-toggle role="switch" aria-label="Modo Bullet" style="width:36px;height:20px;border:0;border-radius:20px;background:#444;padding:3px;cursor:pointer;transition:background .15s;flex-shrink:0;"><span style="display:block;width:14px;height:14px;border-radius:50%;background:white;transition:transform .15s;"></span></button>
            </div>
            <div style="
                display:flex;
                flex-direction:column;
                gap:8px;
                background:#101010;
                border:1px solid #242424;
                border-radius:10px;
                padding:10px;
                font-size:13px;
            ">
                <label for="chess-assist-depth" style="color:#bbb;font-size:12px;">Dificuldade</label>
                <select id="chess-assist-depth" data-depth style="
                    width:100%;
                    background:#171717;
                    color:white;
                    border:1px solid #303030;
                    border-radius:6px;
                    padding:6px 8px;
                    font:13px Arial;
                    cursor:pointer;
                    color-scheme:dark;
                ">
                    <option value="15">Máximo</option>
                    <option value="14">Mestre</option>
                    <option value="12">Profissional</option>
                    <option value="8">Intermediário</option>
                    <option value="5">Normal</option>
                    <option value="1">Iniciante</option>
                </select>
            </div>

            <div style="display:flex;align-items:center;justify-content:space-between;gap:8px;background:#101010;border:1px solid #242424;border-radius:10px;margin-top:8px;padding:10px;">
                <div style="font-size:12px;">Só meus lances</div>
                <button type="button" data-own-only role="switch" aria-label="Só meus lances" style="width:36px;height:20px;border:0;border-radius:20px;background:#292929;padding:3px;cursor:pointer;transition:background .15s;flex-shrink:0;"><span style="display:block;width:14px;height:14px;border-radius:50%;background:white;transition:transform .15s;"></span></button>
            </div>

            <div style="
                display:flex;
                align-items:center;
                justify-content:space-between;
                background:#101010;
                border:1px solid #242424;
                border-radius:10px;
                margin-top:8px;
                padding:10px;
                font-size:13px;
            ">
                <span>Indicator</span>

                <button data-switch style="
                    width:36px;
                    height:20px;
                    background:#444;
                    border:0;
                    border-radius:20px;
                    padding:3px;
                    cursor:pointer;
                    transition:background .15s;
                ">
                    <div style="
                        width:14px;
                        height:14px;
                        background:white;
                        border-radius:50%;
                        transition:transform .15s;
                    "></div>
                </button>
            </div>

            <div style="margin-top:10px;padding:9px 8px;background:#101010;border:1px solid #242424;border-radius:10px;">
                <div style="display:flex;align-items:center;justify-content:space-between;margin-bottom:10px;">
                    <span style="font-size:11px;color:#bbb;">Cor do indicador</span>
                    <span data-color-code style="font:10px monospace;color:#999;"></span>
                </div>
                <div data-palette style="display:grid;grid-template-columns:repeat(8,minmax(0,1fr));align-items:center;justify-items:center;gap:3px;"></div>
                <div style="display:flex;align-items:center;justify-content:space-between;margin-top:10px;">
                    <div style="display:flex;align-items:center;gap:5px;">
                        <span data-color-preview style="display:block;width:19px;height:19px;border:1px solid;border-radius:4px;box-sizing:border-box;"></span>
                        <span data-color-preview-dest style="display:block;width:19px;height:19px;border:1px solid;border-radius:4px;box-sizing:border-box;"></span>
                        <span style="font-size:10px;color:#888;">Prévia</span>
                    </div>
                    <button type="button" data-color-reset title="Restaurar cor original" aria-label="Restaurar cor original" style="border:0;background:none;padding:0 2px;color:#aaa;cursor:pointer;font:11px Arial;">Restaurar</button>
                </div>
            </div>
            </section>

        </div>
    `;

    document.body.append(panel);

    const header = panel.querySelector("[data-header]");
    const close = panel.querySelector("[data-close]");
    const minimize = panel.querySelector("[data-minimize]");
    const body = panel.querySelector("[data-body]");
    const bulletToggle = panel.querySelector("[data-bullet-toggle]");
    const ownToggle = panel.querySelector("[data-own-only]");
    const engineMode = panel.querySelector("[data-engine-mode]");
    const engineDot = panel.querySelector("[data-engine-dot]");
    const engineText = panel.querySelector("[data-engine-text]");
    const tabs = [...panel.querySelectorAll("[data-tab]")];
    const sections = [...panel.querySelectorAll("[data-section]")];
    const palette = panel.querySelector("[data-palette]");
    const colorCode = panel.querySelector("[data-color-code]");
    const colorPreview = panel.querySelector("[data-color-preview]");
    const colorPreviewDest = panel.querySelector("[data-color-preview-dest]");
    const colorReset = panel.querySelector("[data-color-reset]");
    const swatches = [
        ["#b026ff","Roxo Neon"],["#2f7cff","Azul Vivo"],["#00d9ff","Ciano Elétrico"],
        ["#20e35b","Verde Neon"],["#ffd400","Amarelo Vivo"],["#ff3b3b","Vermelho Vivo"],
        ["#ffffff","Branco"]
    ].map(([hex,name]) => {
        const el = document.createElement("button");
        el.type = "button";
        el.title = name;
        el.setAttribute("aria-label",name);
        el.style.cssText = "width:18px;height:18px;padding:0;border:1px solid #ffffff40;border-radius:50%;cursor:pointer;display:grid;place-items:center;font:bold 11px Arial;line-height:1;box-sizing:border-box;outline-offset:2px;background:"+hex+";color:"+(["#ffffff","#ffd400","#00d9ff","#20e35b"].includes(hex)?"#111":"#fff")+";box-shadow:0 0 8px "+hex+"55;";
        el.onclick = () => setIndicatorColor(hex);
        palette.append(el);
        return {el,hex};
    });
    const custom = document.createElement("label");
    custom.title = "Cor personalizada";
    custom.style.cssText = "position:relative;display:grid;place-items:center;width:18px;height:18px;border-radius:50%;background:conic-gradient(#ff3b3b,#ffd400,#20e35b,#00d9ff,#2f7cff,#b026ff,#ff3b3b);cursor:pointer;outline-offset:2px;";
    const customIcon = document.createElement("span");
    customIcon.textContent = "+";
    customIcon.style.cssText = "font:bold 13px Arial;color:#fff;text-shadow:0 1px 3px #000;pointer-events:none;";
    const colorPicker = document.createElement("input");
    colorPicker.type = "color";
    colorPicker.setAttribute("aria-label","Cor personalizada");
    colorPicker.style.cssText = "position:absolute;inset:0;width:100%;height:100%;opacity:0;cursor:pointer;padding:0;border:0;";
    colorPicker.value = indicatorColor;
    custom.append(customIcon,colorPicker);
    palette.append(custom);
    const hint = panel.querySelector("[data-hint]");
    const review = panel.querySelector("[data-review]");
    const comment = panel.querySelector("[data-comment]");
    const button = panel.querySelector("[data-switch]");
    const knob = button.firstElementChild;
    const difficulty = panel.querySelector("[data-depth]");
    difficulty.value = depth;

    function movePanel(x,y) {
        Object.assign(panel.style,{
            bottom:"auto",
            right:"auto",

            left:Math.max(
                0,
                Math.min(x,innerWidth-panel.offsetWidth)
            )+"px",

            top:Math.max(
                0,
                Math.min(y,innerHeight-panel.offsetHeight)
            )+"px"
        });
    }

    try {
        const p = JSON.parse(
            localStorage.getItem("chessAssistPosition")
        );

        if (
            p &&
            Number.isFinite(p.x) &&
            Number.isFinite(p.y)
        ) {
            movePanel(p.x,p.y);
        }
    } catch {}

    function selectTab(name, reposition = true) {
        if (!tabs.some(el => el.dataset.tab === name)) name = "analysis";
        const r = panel.getBoundingClientRect();
        for (const el of tabs) {
            const selected = el.dataset.tab === name;
            el.style.background = selected ? "#202020" : "none";
            el.style.borderColor = selected ? "#343434" : "transparent";
            el.style.color = selected ? "#f5f5f5" : "#999";
            el.setAttribute("aria-selected", String(selected));
            el.tabIndex = selected ? 0 : -1;
        }
        for (const el of sections) {
            el.style.display = el.dataset.section === name ? "" : "none";
        }
        if (reposition) movePanel(r.left,r.top);
    }
    for (const el of tabs) {
        el.onclick = () => selectTab(el.dataset.tab);
        el.onkeydown = e => {
            if (!["ArrowLeft","ArrowRight","Home","End"].includes(e.key)) return;
            e.preventDefault();
            const i = tabs.indexOf(el);
            const next = e.key==="Home" ? 0 : e.key==="End" ? tabs.length-1 :
                (i+(e.key==="ArrowRight"?1:-1)+tabs.length)%tabs.length;
            selectTab(tabs[next].dataset.tab);
            tabs[next].focus();
        };
    }
    selectTab("analysis",false);

    let drag = null;

    header.onpointerdown = e => {
        if (
            close.contains(e.target) ||
            minimize.contains(e.target) ||
            e.button !== 0
        ) return;

        const r = panel.getBoundingClientRect();

        drag = [
            e.clientX-r.left,
            e.clientY-r.top
        ];

        header.setPointerCapture(e.pointerId);
        header.style.cursor = "grabbing";
        e.preventDefault();
    };

    header.onpointermove = e => {
        if (!drag) return;

        movePanel(
            e.clientX-drag[0],
            e.clientY-drag[1]
        );
    };

    function endDrag() {
        if (!drag) return;

        drag = null;
        header.style.cursor = "grab";

        const r = panel.getBoundingClientRect();

        try {
            localStorage.setItem(
                "chessAssistPosition",
                JSON.stringify({
                    x:r.left,
                    y:r.top
                })
            );
        } catch {}
    }

    header.onpointerup = endDrag;
    header.onpointercancel = endDrag;
    header.onlostpointercapture = endDrag;

    function resize() {
        const r = panel.getBoundingClientRect();
        movePanel(r.left,r.top);
    }

    minimize.onclick = () => {
        const r = panel.getBoundingClientRect();
        minimized = !minimized;
        body.style.display = minimized ? "none" : "";
        minimize.textContent = minimized ? "+" : "−";
        minimize.title = minimized ? "Restaurar" : "Minimizar";
        minimize.setAttribute("aria-label",minimize.title);
        minimize.setAttribute("aria-expanded",String(!minimized));
        movePanel(r.left,r.top);
    };

    window.addEventListener("resize",resize);

    function overlay(css) {
        const el = document.createElement("div");

        el.style.cssText = `
            position:fixed;
            pointer-events:none;
            display:none;
            box-sizing:border-box;
            z-index:2147483644;
            ${css}
        `;

        document.body.append(el);

        return el;
    }

    const origin = overlay(`
        background:#6d28d980;
        border:2px solid #a855f7;
    `);

    const dest = overlay(`
        background:#c084fc80;
        border:2px solid #c084fc;
    `);

    function applyIndicatorColor() {
        const defaultColor = indicatorColor.toLowerCase()==="#a855f7";
        origin.style.backgroundColor = defaultColor ? "#6d28d980" : indicatorColor+"66";
        origin.style.borderColor = indicatorColor;
        dest.style.backgroundColor = defaultColor ? "#c084fc80" : indicatorColor+"99";
        dest.style.borderColor = defaultColor ? "#c084fc" : indicatorColor;
        button.style.background = indicator ? "#707070" : "#292929";
        colorCode.textContent = indicatorColor.toUpperCase();
        colorPicker.value = indicatorColor;
        let matched = false;
        for (const {el,hex} of swatches) {
            const selected = hex === indicatorColor.toLowerCase();
            matched ||= selected;
            el.textContent = selected ? "✓" : "";
            el.style.outline = selected ? "1px solid #ddd" : "none";
            el.setAttribute("aria-pressed",String(selected));
        }
        custom.style.outline = matched ? "none" : "1px solid #ddd";
        colorPreview.style.backgroundColor = origin.style.backgroundColor;
        colorPreview.style.borderColor = origin.style.borderColor;
        colorPreviewDest.style.backgroundColor = dest.style.backgroundColor;
        colorPreviewDest.style.borderColor = dest.style.borderColor;
    }

    function setIndicatorColor(hex) {
        if (!/^#[0-9a-f]{6}$/i.test(hex)) return;
        indicatorColor = hex.toLowerCase();
        applyIndicatorColor();
        try {
            localStorage.setItem("chessIndicatorColor",indicatorColor);
        } catch {}
    }

    colorPicker.oninput = () => setIndicatorColor(colorPicker.value);
    colorReset.onclick = () => setIndicatorColor("#a855f7");

    function hideMarkers() {
        origin.style.display = "none";
        dest.style.display = "none";
    }

    function updateSwitch() {
        applyIndicatorColor();

        knob.style.transform =
            indicator ? "translateX(16px)" : "none";

        button.setAttribute(
            "aria-pressed",
            String(indicator)
        );

        if (!indicator) hideMarkers();

        try {
            localStorage.setItem(
                "chessIndicatorEnabled",
                String(indicator)
            );
        } catch {}
    }

    button.onclick = () => {
        indicator = !indicator;
        updateSwitch();
    };

    updateSwitch();

    const getBoard = () => document.querySelector(
        "wc-chess-board, chess-board"
    );

    function getFen(board) {
        try {
            const f = board?.game?.getFEN?.();

            return typeof f === "string" &&
                f.split(/\s+/).length >= 6
                    ? f : null;
        } catch {
            return null;
        }
    }

    const squares = Array.from(
        {length:64},
        (_,i) => "abcdefgh"[i%8]+
            (8-Math.floor(i/8))
    );

    function parse(fen) {
        const [placement,turn,,,half,full] =
            fen.split(/\s+/);

        const cells = placement
            .replace(/\//g,"")
            .replace(/[1-8]/g,n=>".".repeat(+n));

        return {
            cells,
            turn,
            ply:(+full-1)*2+(turn==="b"?1:0),
            half:+half
        };
    }

    const index = s => squares.indexOf(s);

    const color = p => !p || p==="."
        ? null
        : p===p.toUpperCase() ? "w" : "b";

    const pieceAt = (fen,s) =>
        parse(fen).cells[index(s)];

    function actualMove(before,after) {
        const a = parse(before);
        const b = parse(after);

        if (
            b.ply !== a.ply+1 ||
            a.turn === b.turn
        ) return null;

        const from = [];
        const to = [];

        for (let i=0;i<64;i++) {
            if (
                color(a.cells[i])===a.turn &&
                b.cells[i]==="."
            ) from.push(i);

            if (
                color(b.cells[i])===a.turn &&
                a.cells[i]!==b.cells[i]
            ) to.push(i);
        }

        const king = from.find(
            i=>a.cells[i].toLowerCase()==="k"
        );

        const f = king ??
            (from.length===1 ? from[0] : null);

        if (f==null) return null;

        const t = king!=null
            ? to.find(
                i=>b.cells[i].toLowerCase()==="k"
            )
            : to.length===1 ? to[0] : null;

        if (t==null) return null;

        const promo =
            a.cells[f].toLowerCase()==="p" &&
            b.cells[t].toLowerCase()!=="p"
                ? b.cells[t].toLowerCase()
                : "";

        return squares[f]+squares[t]+promo;
    }

    function expected(data,fen,side) {
        let w;

        if (
            data.mate!=null &&
            Number.isFinite(Number(data.mate))
        ) {
            const m = Number(data.mate);

            w = m===0
                ? (parse(fen).turn==="w"?0:1)
                : m>0?1:0;

        } else if (
            data.evaluation!=null &&
            Number.isFinite(Number(data.evaluation))
        ) {
            w = 1/(1+Math.exp(
                -0.8*Number(data.evaluation)
            ));

        } else {
            return null;
        }

        return side==="w" ? w : 1-w;
    }

    function classify(before,after,a,b) {
        const move = actualMove(before,after);

        if (!move) return null;

        const side = parse(before).turn;

        const x = expected(a,before,side);
        const y = expected(b,after,side);

        if (x===null || y===null) return null;

        const loss = Math.max(0,x-y);

        const label =
            move===a.move ? "Best" :
            loss<.02 ? "Excellent" :
            loss<.05 ? "Good" :
            loss<.10 ? "Inaccuracy" :
            loss<.20 ? "Mistake" :
            "Blunder";

        return {move,side,loss,label};
    }

    function copyImage(board,s,p,target) {
        const cls =
            (color(p)||"w")+p.toLowerCase();

        const sq =
            (s.charCodeAt(0)-96)+s[1];

        for (const root of [
            board,
            board?.shadowRoot
        ].filter(Boolean)) {

            const el =
                root.querySelector(
                    `.piece.${cls}.square-${sq}`
                ) ||
                root.querySelector(
                    `.piece.${cls}`
                );

            if (!el) continue;

            const bg =
                getComputedStyle(el).backgroundImage;

            const img = el.matches("img")
                ? el
                : el.querySelector("img");

            if (bg && bg!=="none") {
                Object.assign(target.style,{
                    backgroundImage:bg,
                    backgroundSize:"contain",
                    backgroundPosition:"center",
                    backgroundRepeat:"no-repeat"
                });

                return;
            }

            if (img?.src) {
                const copy =
                    document.createElement("img");

                copy.src = img.currentSrc || img.src;

                copy.style.cssText = `
                    width:100%;
                    height:100%;
                    object-fit:contain;
                `;

                target.append(copy);

                return;
            }
        }
    }

    function playerSide(board) {
        return board.classList.contains("flipped") ||
            board.getAttribute("orientation")==="black" ? "b" : "w";
    }

    function squareRect(board,s) {
        const r = board.getBoundingClientRect();

        const flip = playerSide(board)==="b";

        let x = s.charCodeAt(0)-97;
        let y = 8-Number(s[1]);

        if (flip) {
            x = 7-x;
            y = 7-y;
        }

        const w = r.width/8;
        const h = r.height/8;

        return {
            x:r.left+x*w,
            y:r.top+y*h,
            w,
            h
        };
    }

    function mark(board,s,el) {
        if (!indicator || finished) {
            el.style.display = "none";
            return;
        }

        const r = squareRect(board,s);

        Object.assign(el.style,{
            left:r.x+"px",
            top:r.y+"px",
            width:r.w+"px",
            height:r.h+"px",
            display:"block"
        });
    }

    let active = true;
    let finished = false;
    let current = null;
    let previous = null;
    let busy = false;
    let retryAt = 0;
    let lastPath = location.pathname;
    let lastGame = null;
    let lastPly = null;
    let renderedKey = null;
    let inFlight = null;
    let opponentMove = null;
    let ownSide = null;
    let commentKey = null;

    const cache = new Map();
    const queue = [];
    let controller = new AbortController();

    function eligible(fen) {
        return Boolean(fen && (!ownOnly || (!finished && ownSide && fen===current && parse(fen).turn===ownSide)));
    }

    function cancelPending() {
        if (!busy || !inFlight) return;
        analysisVersion++;
        controller.abort();
        controller = new AbortController();
        inFlight = null;
    }

    function updateOwnUI() {
        ownToggle.style.background = ownOnly ? "#707070" : "#292929";
        ownToggle.firstElementChild.style.transform = ownOnly ? "translateX(16px)" : "none";
        ownToggle.setAttribute("aria-checked",String(ownOnly));
        review.style.display = ownOnly ? "none" : "";
        comment.parentElement.style.display = ownOnly ? "none" : "";
    }

    function resetAnalysis() {
        cancelPending();
        analysisVersion++;

        cache.clear();
        commentKey = null;
        if (opponentMove) comment.textContent = "Analisando lance...";
        queue.length = 0;
        inFlight = null;
        renderedKey = null;
        retryAt = 0;
        hideMarkers();
        if (current) {
            if (!finished) hint.textContent = "Calculando...";
            if (previous) {
                review.textContent = "Último lance: analisando...";
                add(previous);
            }
            add(current);
        }
        if (opponentMove) {
            add(opponentMove.before);
            add(opponentMove.after);
        }
        resize();
        process();
    }

    function updateBulletUI() {
        bulletToggle.style.background = bulletMode ? "#707070" : "#292929";
        bulletToggle.firstElementChild.style.transform = bulletMode ? "translateX(16px)" : "none";
        bulletToggle.setAttribute("aria-checked",String(bulletMode));
        engineText.textContent = bulletMode ? "BULLET ACTIVE" : "ENGINE READY";
        engineMode.style.color = bulletMode ? "#f5f5f5" : "#bdbdbd";
        engineMode.style.borderColor = bulletMode ? "#484848" : "#303030";
        engineDot.style.background = bulletMode ? "#f5f5f5" : "#888";
        engineDot.style.boxShadow = bulletMode ? "0 0 5px #ffffff80" : "none";
    }

    difficulty.onchange = () => {
        const next = difficulty.value;
        if (!Object.prototype.hasOwnProperty.call(levels,next) || next===depth) return;
        depth = next;
        try { localStorage.setItem("chessAssistDepth",depth); } catch {}
        updateBulletUI();
        resetAnalysis();
    };
    bulletToggle.onclick = () => {
        bulletMode = !bulletMode;
        try { localStorage.setItem("chessAssistBullet",String(bulletMode)); } catch {}
        updateBulletUI();
        resetAnalysis();
    };
    updateBulletUI();
    ownToggle.onclick = () => {
        ownOnly = !ownOnly;
        try { localStorage.setItem("chessAssistOwnOnly",String(ownOnly)); } catch {}
        clearComment();
        review.textContent = "Último lance: aguardando";
        updateOwnUI();
        resetAnalysis();
        tick();
    };
    updateOwnUI();

    function add(fen) {
        if (
            !eligible(fen) ||
            cache.has(fen) ||
            queue.includes(fen) ||
            fen===inFlight
        ) return;

        queue.push(fen);

        while (queue.length>6) queue.shift();
    }

    function gameEnded(board) {
        const game = board?.game;

        try {
            if (game?.isGameOver?.()===true) {
                return true;
            }

            if (game?.game_over?.()===true) {
                return true;
            }
        } catch {}

        const result = [
            ...document.querySelectorAll(`
                .game-over-modal-content,
                .game-over-message-component,
                .game-result-component,
                .game-over-modal-shell-content,
                .daily-game-footer-game-over,
                .game-over-dialog
            `)
        ].some(
            el=>el.getClientRects().length>0
        );

        return result;
    }

    function clearComment() {
        opponentMove = null;
        commentKey = null;
        comment.textContent = "Aguardando lance...";
    }

    function resetGame() {
        clearComment();
        ownSide = null;
        finished = false;
        current = null;
        previous = null;
        renderedKey = null;
        queue.length = 0;

        hideMarkers();

        review.textContent =
            "Último lance: aguardando";
    }

    function describeOpponentMove(before,after,move) {
        const from = move.slice(0,2), to = move.slice(2,4);
        const piece = pieceAt(before,from)?.toLowerCase();
        const target = pieceAt(before,to)?.toLowerCase();
        const name = names[piece] || "Peça";
        if (piece==="k" && Math.abs(from.charCodeAt(0)-to.charCodeAt(0))===2) {
            return to[0]==="g" ? "Fez o roque pequeno." : "Fez o roque grande.";
        }
        let description = name+" de "+from+" para "+to+".";
        if (target && target!==".") description = name+" capturou "+names[target].toLowerCase()+" em "+to+".";
        else if (piece==="p" && from[0]!==to[0]) description = "Capturou um peão en passant em "+to+".";
        if (move[4]) description += " Promoveu a "+names[move[4]].toLowerCase()+".";
        return description;
    }

    function drawOpponentComment() {
        if (!opponentMove) return;
        const {before,after,move} = opponentMove;
        const a = cache.get(before), b = cache.get(after);
        const key = before+"|"+after+"|"+depth+"|"+Boolean(a)+Boolean(b);
        if (key===commentKey) return;
        commentKey = key;
        const action = describeOpponentMove(before,after,move);
        const result = a && b ? classify(before,after,a,b) : null;
        const verdicts = {
            Best: "Melhor lance encontrado pelo motor.",
            Excellent: "Excelente lance. Praticamente não perdeu vantagem.",
            Good: "Bom lance. A avaliação mudou pouco.",
            Inaccuracy: "Imprecisão. O motor encontrou alternativas melhores.",
            Mistake: "Erro. A posição do adversário piorou.",
            Blunder: "Erro grave. O adversário perdeu uma parte importante da vantagem ou agravou sua posição."
        };
        comment.replaceChildren();
        const actionEl = document.createElement("div");
        actionEl.textContent = action;
        const verdict = document.createElement("div");
        verdict.style.marginTop = "4px";
        verdict.style.color = result ? labels[result.label][1] : "#aaa";
        verdict.textContent = result ? verdicts[result.label] : a && b ? "Sem avaliação disponível." : "Analisando...";
        comment.append(actionEl,verdict);
        if (result && b.mate!=null && Number.isFinite(Number(b.mate)) && Number(b.mate)!==0) {
            const mate = Number(b.mate);
            const favored = mate>0 ? "w" : "b";
            const note = document.createElement("div");
            note.style.marginTop = "4px";
            note.textContent = favored===result.side ? "O motor prevê mate a favor do adversário." : "O motor prevê mate contra o adversário.";
            comment.append(note);
        }
    }

    function drawReview() {
        if (
            !previous ||
            !current ||
            !actualMove(previous,current)
        ) return;

        const a = cache.get(previous);
        const b = cache.get(current);

        if (!a || !b) {
            review.textContent =
                "Último lance: analisando...";
            return;
        }

        const result =
            classify(previous,current,a,b);

        if (!result) {
            review.textContent =
                "Último lance: sem avaliação";

            return;
        }

        const [url,c] = labels[result.label];

        review.replaceChildren();

        const row =
            document.createElement("div");

        row.style.cssText = `
            display:flex;
            align-items:center;
            gap:7px;
        `;

        const circle =
            document.createElement("img");

        circle.src = url;
        circle.alt = result.label;

        circle.style.cssText = `
            width:25px;
            height:25px;
            object-fit:contain;
            flex-shrink:0;
        `;

        const text =
            document.createElement("div");

        const title =
            document.createElement("b");

        title.style.color = c;
        title.textContent = result.label;

        const detail =
            document.createElement("div");

        detail.style.fontSize = "11px";

        detail.textContent =
            (result.side==="w"?"Brancas":"Pretas")+
            " · "+result.move.slice(0,2)+
            " → "+result.move.slice(2,4);

        text.append(title,detail);
        row.append(circle,text);
        review.append(row);
    }

    function drawHint(board,data) {
        if (finished) {
            hint.innerHTML = `
                <div style="
                    color:#aaa;
                    text-align:center;
                    padding:8px 0;
                ">
                    Partida encerrada
                </div>
            `;

            return;
        }

        if (ownOnly && !eligible(current)) {
            hint.textContent = "Aguardando sua vez...";
            return;
        }

        if (!data) {
            hint.textContent = "Calculando...";
            return;
        }

        if (!data.move) {
            hint.textContent =
                "Sem jogadas disponíveis";

            return;
        }

        const p = pieceAt(
            current,data.move.slice(0,2)
        );

        if (!p || !names[p.toLowerCase()]) {
            hint.textContent =
                "Peça indisponível";

            return;
        }

        hint.replaceChildren();

        const row =
            document.createElement("div");

        row.style.cssText = `
            display:flex;
            align-items:center;
            gap:10px;
        `;

        const img =
            document.createElement("div");

        img.style.cssText = `
            width:46px;
            height:46px;
            flex-shrink:0;
        `;

        const text =
            document.createElement("div");

        const title =
            document.createElement("b");

        title.textContent =
            names[p.toLowerCase()];

        const coords =
            document.createElement("div");

        coords.style.cssText =
            "color:#e5e5e5;margin-top:4px";

        coords.textContent =
            data.move.slice(0,2)+" → "+
            data.move.slice(2,4);

        text.append(title,coords);
        row.append(img,text);
        hint.append(row);

        copyImage(
            board,
            data.move.slice(0,2),
            p,
            img
        );

        const info =
            document.createElement("div");

        info.style.cssText = `
            font-size:12px;
            color:#aaa;
            margin-top:6px;
        `;

        info.textContent =
            data.mate!=null
                ? "Mate em "+data.mate
                : "Avaliação: "+
                    (data.evaluation??"—");

        hint.append(info);

        if (data.move[4]) {
            const promo =
                document.createElement("div");

            promo.textContent =
                "Promover: "+names[data.move[4]];

            hint.append(promo);
        }
    }

    async function process() {
        if (
            !active ||
            busy ||
            !queue.length ||
            Date.now()<retryAt
        ) return;

        const fen = queue.shift();

        if (!eligible(fen) || cache.has(fen)) return;

        busy = true;
        inFlight = fen;
        const version = analysisVersion;
        const requestedDepth = bulletMode ? String(Math.min(3,Number(depth))) : depth;
        let rateLimitDelay = 0;

        try {
            const response = await fetch(
                "https://stockfish.online/api/s/v2.php"+
                "?depth="+requestedDepth+"&fen="+
                encodeURIComponent(fen),
                {signal:controller.signal}
            );

            if (!response.ok) {
                if (response.status === 429) {
                    const value = response.headers.get("Retry-After");
                    const seconds = value ? Number(value) : NaN;
                    const wait = Number.isFinite(seconds) ? seconds*1000 : Date.parse(value || "")-Date.now();
                    rateLimitDelay = Math.max(5000,Number.isFinite(wait)?wait:0);
                }
                throw Error(
                    "HTTP "+response.status
                );
            }

            const data = await response.json();

            if (!data.success) throw Error("API");
            if (!active || version!==analysisVersion || !eligible(fen)) return;

            const m =
                data.bestmove?.split(/\s+/)[1];

            data.move =
                /^[a-h][1-8][a-h][1-8][qrbn]?$/.test(
                    m||""
                ) ? m : null;

            cache.set(fen,data);

            if (cache.size>64) {
                cache.delete(
                    cache.keys().next().value
                );
            }

            retryAt = Date.now()+(bulletMode ? 120 : 500);

        } catch {
            if (!active || version!==analysisVersion) return;

            retryAt = Date.now()+Math.max(rateLimitDelay,bulletMode ? 500 : 2000);

            inFlight = null;

            if (
                ((!finished && (fen===current || fen===previous)) ||
                    (opponentMove && (fen===opponentMove.before || fen===opponentMove.after)))
            ) {
                add(fen);
                if (eligible(fen)) hint.textContent = "Reconectando...";
            }

        } finally {
            if (active && version!==analysisVersion) {
                retryAt = Math.max(retryAt,Date.now()+Math.max(rateLimitDelay,bulletMode ? 120 : 500));
            }
            busy = false;
            inFlight = null;
            renderedKey = null;
        }
    }

    function tick() {
        if (!active) return;

        const board = getBoard();
        const fen = getFen(board);

        if (!board || !fen) {
            if (ownOnly) cancelPending();
            hideMarkers();

            current = null;
            previous = null;
            lastGame = null;
            lastPly = null;
            ownSide = null;
            clearComment();
            queue.length = 0;
            renderedKey = null;

            hint.textContent =
                "Aguardando tabuleiro...";

            return;
        }

        const ply = parse(fen).ply;

        const newGame =
            location.pathname!==lastPath ||
            (
                lastGame &&
                board.game!==lastGame
            ) ||
            (
                finished &&
                lastPly!==null &&
                lastPly>1 &&
                ply<=1 &&
                !gameEnded(board)
            );

        if (newGame) resetGame();

        lastPath = location.pathname;
        lastGame = board.game;
        lastPly = ply;

        const side = playerSide(board);
        if (ownSide!==null && ownSide!==side) {
            clearComment();
            if (ownOnly) { cancelPending(); queue.length = 0; renderedKey = null; }
        }
        ownSide = side;

        if (fen!==current) {
            previous =
                current &&
                actualMove(current,fen)
                    ? current
                    : null;

            current = fen;
            if (ownOnly) {
                if (inFlight && inFlight!==current) cancelPending();
                queue.length = 0;
            }
            renderedKey = null;

            hideMarkers();

            if (previous) {
                add(previous);
                const move = actualMove(previous,current);
                if (!ownOnly && move && parse(previous).turn!==ownSide) {
                    opponentMove = {before:previous,after:current,move};
                    commentKey = null;
                }
            }

            add(current);
        }

        const data = cache.get(current);

        if (
            gameEnded(board) ||
            (data && Number(data.mate)===0 &&
                data.mate!=null)
        ) {
            if (!finished) {
                finished = true;
                renderedKey = null;
            }
        }

        if (ownOnly) {
            if (!eligible(current)) {
                queue.length = 0;
                cancelPending();
            } else {
                add(current);
            }
        }

        const renderKey =
            current+"|"+
            Boolean(data)+"|"+
            Boolean(previous&&cache.has(previous))+
            "|"+finished;

        if (renderKey!==renderedKey) {
            renderedKey = renderKey;

            drawHint(board,data);
            if (!ownOnly) drawReview();
        }

        if (
            !finished &&
            indicator &&
            eligible(current) &&
            data?.move
        ) {
            mark(
                board,
                data.move.slice(0,2),
                origin
            );

            mark(
                board,
                data.move.slice(2,4),
                dest
            );
        } else {
            hideMarkers();
        }

        if (!ownOnly && opponentMove) {
            add(opponentMove.before);
            add(opponentMove.after);
            drawOpponentComment();
        }
        process();
    }

    const timer = setInterval(tick,250);

    window.chessAssistStop = () => {
        active = false;

        controller.abort();
        clearInterval(timer);

        window.removeEventListener(
            "resize",resize
        );

        [panel,origin,dest].forEach(
            e=>e.remove()
        );
    };

    close.onclick = window.chessAssistStop;

    tick();
})();
