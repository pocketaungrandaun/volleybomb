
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
        width:258px;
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
            #chess-assist-panel [data-tab] {flex-direction:column;gap:4px!important;padding:6px 3px!important;font-size:11px!important;}
            #chess-assist-panel [data-tab-art] {opacity:.55;transition:opacity .15s;}
            #chess-assist-panel [data-tab][aria-selected="true"] [data-tab-art],#chess-assist-panel [data-tab]:hover [data-tab-art] {opacity:1;}
            #chess-assist-panel [data-palette] button {transition:transform .12s;}
            #chess-assist-panel [data-palette] button:hover {transform:scale(1.15);}
            #chess-assist-panel [data-bullet-toggle]:hover {filter:brightness(1.15);}
            #chess-assist-panel [data-level-trigger] {width:100%;display:flex;align-items:center;justify-content:space-between;gap:8px;background:linear-gradient(180deg,#191919,#141414);border:1px solid #353535;color:#f5f5f5;border-radius:8px;padding:9px 10px;box-sizing:border-box;font-size:12px;text-align:left;cursor:pointer;transition:border-color .15s,background .15s;}
            #chess-assist-panel [data-level-trigger]:hover,#chess-assist-panel [data-level-trigger][aria-expanded="true"] {border-color:#626262;background:#1c1c1c;}
            #chess-assist-panel [data-level-chevron] {transition:transform .15s;color:#aaa;flex-shrink:0;}
            #chess-assist-panel [data-level-trigger][aria-expanded="true"] [data-level-chevron] {transform:rotate(180deg);}
            #chess-assist-panel [data-level-list] {padding:4px;background:#0b0b0b;border:1px solid #303030;border-radius:8px;box-shadow:0 5px 16px #0006;}
            #chess-assist-panel [data-level-option] {display:flex;align-items:center;justify-content:space-between;width:100%;gap:6px;background:transparent;border:1px solid transparent;border-radius:5px;padding:7px 8px;text-align:left;color:#bdbdbd;cursor:pointer;font:12px system-ui,sans-serif;box-sizing:border-box;}
            #chess-assist-panel [data-level-option]:hover,#chess-assist-panel [data-level-option]:focus-visible {background:#202020;color:#fff;}
            #chess-assist-panel [data-level-option][aria-selected="true"] {background:#242424;border-color:#383838;color:#fff;}
            #chess-assist-panel [data-level-option] svg {visibility:hidden;}
            #chess-assist-panel [data-level-option][aria-selected="true"] svg {visibility:visible;}
            #chess-assist-panel [data-opening-search] {width:100%;box-sizing:border-box;background:#151515;border:1px solid #333;border-radius:7px;color:#eee;padding:9px 8px;font:12px system-ui,sans-serif;outline:none;user-select:text;}
            #chess-assist-panel [data-opening-search]:focus {border-color:#777;}
            #chess-assist-panel [data-opening-entry] {width:100%;display:flex;align-items:flex-start;gap:7px;text-align:left;border:1px solid transparent;border-radius:6px;background:none;padding:8px 6px;color:#ddd;cursor:pointer;box-sizing:border-box;font:11px system-ui,sans-serif;}
            #chess-assist-panel [data-opening-entry]:hover {background:#202020;color:#fff;}
            #chess-assist-panel [data-opening-entry][aria-pressed="true"] {background:#242424;border-color:#414141;color:#fff;}
            #chess-assist-panel [data-opening-action] {border:1px solid #303030;background:#171717;color:#ddd;padding:6px 8px;border-radius:6px;cursor:pointer;font:11px system-ui,sans-serif;}
            #chess-assist-panel [data-opening-action]:hover {background:#252525;color:#fff;}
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
                    <img data-tab-art src="data:image/webp;base64,UklGRnIDAABXRUJQVlA4WAoAAAAQAAAAHwAAHwAAQUxQSKgBAAABkKxt2xlJz//nG3tpm6ke27Y9U52MbS1tHsDMEdg2trZtqznf4k9Vj9cRMQH8X4q3Mq0CNifGmgS5ZKLq3QKeyUHyxfdmjgHHJFF3T2UsYEyhRQee6qm9fTFEGuOM1f4IYNn3deX85Qu2al88sCJExrN6OgbzaR2uzkJwTT4n0F4OHuPeFAQW3ytkDbby4E1X1jpx7R2B4ebm1Anh++GIMYXPq+o0Z1QSsltV9Xt34yF0SNPv9aJ6RQlLnfRKWCHl9estbws48QSWhoeOHzt6+Pj6fELsbVoL2hLVEzGAJWEu/NdpbRAS9EIAj2Lb1+UntxVir9PaIHgRo7SnI5S4oHq5IYL/Jq0tQkLHQ6h4S4cPy9CF1H71vS1CMr0Qoe4z7QNVT+jJ5+mtEXKQl6Yfvrcjl8Bc/dwKIdm49rJ0SnvTGAELVcrikXSq9maIPqiB4HpgST6u7Yfq9QrkttaznuflEs+11nrWGalNJu7Nxy8c/WNa9dq1Uny/ru/7Md/3Y3503VgZp7f+wk+O9BkbhGEQhKPDMWPGjA7DIAyCIEgNgzHdnH89VlA4IKQBAADwBwCdASogACAAPm0uk0ckIiGhMBgIAIANiWkACBA4gaEB6JP+X5LPmz/p+4b+n3/L4Dn9N1vbWFXe099QspM7jvefEY0iwAAA/v35FsR6Y4ASHpdWboK9FeaLrZsij0CHvqZfK7f8JWFv4a6CcHfbXen7/IqIHeEnwX54fe/fqn4gqP/JnM9IfV8m4d4pWmH48GIu/jGrAU3RkTFTqGY2n6cRnjy9Pt+l+b0o03esoAkawQmv6ZBHOWy/+L6ViM7ojI6o013JVSDj0755XDHxHclVRf2xWPsU3KE1j413yybnxTOk4ip9c//+m54I1+bw/07RDdNaabIpG5ZrFUJHFsp/wT1Y+3giGgptxKwm8WnrrdbMCU40L8Og/AMD40MLPCFLtOf1i1edn3i7Y4mcseY3ln4OLuGHZI4enJVvP0xhmp0zzpKcvE5n0UoD7wZdm7O0Rulcegc3QAiwUWhu/7mr9ijtyJTBfiCzbhi8jpuvwaRvIdkOPYrWS0nlv9ZCQeB0a5yJTLcrEFx6YlVcye9s5xJXjxIksWjoxDPMIoMgAAA=" alt="" aria-hidden="true" width="18" height="18" style="display:block;width:18px;height:18px;object-fit:contain;flex-shrink:0;pointer-events:none;">
                    Análise
                </button>
                <button type="button" role="tab" data-tab="openings" id="chess-assist-tab-openings" aria-controls="chess-assist-section-openings" style="flex:1.15;display:flex;align-items:center;justify-content:center;gap:4px;padding:7px 3px;border:1px solid transparent;border-radius:5px;background:none;color:#999;cursor:pointer;font:11px Arial;">
                    <img data-tab-art src="data:image/webp;base64,UklGRkoDAABXRUJQVlA4WAoAAAAQAAAAHwAAHwAAQUxQSM4BAAABkENt26FH9zvzzY9UWauzbdu2bdu27d1qs3367czYtm3jK2ZytkwbERNAa1DEd/6Vd88PjQJEgCH7n72/vrSdiINY8rkxIzKuoC7uAMCuqNr8uMj0hl+GMmxAyknAGnAlK6xzu4C8m4NdwNY8nLu/CqrZgiWA9TA95bUXMCwW1gR96GM7r3dm7BElhqlg1WbEMg1RsqpgR91d28UQEvehALHo678QExHFqly+PXCINpOdDNY0a70JE1GszDf/3bddiibFwTB2NTTX6vIOIpisyuPvA4coUveiMOiudXVTnV6Bcgr4DxHP5T1fmmv1GoeV+fxziiZlH0pEhFu6rrm4GwaKVfn8e2i7HEXqXhRiykjdVKf9UGIrIMDhShRpB5RHKTe3GqpqGkJQlnKrtfktXI4ifRP2AZXavgv73MKWoiXB/97H12enDly/bfeubWvmTjn71u/BpxxpIZLfOaHfA9KqU44BHIqtSvv3PTQngr8OF6O6bFo2d+6ceWsfJgX36B6Y9nTtvNnz5i/Z0jXwnu2cLi8uKizIy0wK+KbzcvXPgITM3IKioqIKfcs2euvkXu18XC5v214zDyRlHJrR09fjcvm07zV58zhbaxdWUDggVgEAAHAHAJ0BKiAAIAA+aSiSRaQioZgGAEAGhLSAB0WinJ6+QzV16gf6q/6ngL/1ya82mklkLmj5CCVTuH7wU31AH0zvPnhQAP7/tVUhS/wZwVCFBNxD650rvmHWQbE/ZfN8Y9vza4n5epp83kuYYbq/i3t/nINcILK89Q/xRy/+FE/nq0nshi1WO4m+jFr+DTy5Z9fa24blvyHx2yJ7/yDhCZBLtn30zAQoczIieciAzLIMHahTIM5dj0JM3KvIxl/YT0S5/fQOHnnOymyafy/f+af8aEz/WX8zs+kBwj8XXGuusNFiw38eksaDHUrJKymymp8QdiJe8pes/9wJHluawKRzAb0Rz9lR59svvA5G8ho9Y8OI2AlKyjwavpGma0hUG+1dioJ6fZY5LxZDyqXZRiCxlzYzN8CDiGF6JClHOijkbOSw31B/BuA3hj/rS7mimZ99K+QAAA==" alt="" aria-hidden="true" width="18" height="18" style="display:block;width:18px;height:18px;object-fit:contain;flex-shrink:0;pointer-events:none;">
                    <span data-library-tab-label>Aberturas</span>
                </button>
                <button type="button" role="tab" data-tab="settings" id="chess-assist-tab-settings" aria-controls="chess-assist-section-settings" style="flex:1;display:flex;align-items:center;justify-content:center;gap:5px;padding:7px 4px;border:1px solid transparent;border-radius:5px;background:none;color:#999;cursor:pointer;font:12px Arial;">
                    <img data-tab-art src="data:image/webp;base64,UklGRsQCAABXRUJQVlA4WAoAAAAQAAAAHwAAHwAAQUxQSKIBAAAFoAPbtmnb6nOtZ9u27RfZtm3btm1bmW3btm3j7DU/jqIXR8QE8JdoXNKOmc/M/yIaDqNqvXy75Ea+R2VeoMGJI+D9R5W+Jzp3sQrhbDnQETFNrivRvrdYesuiqCAKuAgzZwIVWzmNWT7vxag/uk7ZZEDECSqizq7dSMDbbyp9zHR+bVvCaYxaL+fu6PdyHqv0HYd1PonkqaCow79ovMYZT63zjMM44n37RbBiEOQPYI3D/Ck5LcvP+YNBUaeEsejxrcvTT1jegsDJCoAiKoLD/hnzrhTUW9/itVW9/AQYNpwQ2y6L9ivWg+gAU3sB0VMriIIAxrf+VTlovKrEK4s8/EIYy+xeuzrrlPkdCCwCGN//rIr4qk1P+Wv2QFEUVfyLxm6Q6eq6H6IYR9JP3wnWoNbLvDfxrWw3yrxCMc4R0fPnCHj1V/k3KU9eqEw4G/dxRMye/3zUH82Wn7OA+lE0wrwFQM32nsYqnvNq9G8tluwWEf6vAs6uWEXAp5ereIkvHatFOI1gfUV3fLpR/H6p9+KCU4d/49L1zH5oyhdR/roBVlA4IPwAAAAQBgCdASogACAAPm0wlEckIyIhKAqogA2JaQAFEB7mEUAOzRqnBlUvzNjY4ER1U7ykYTpR1VCJ9AAA/vx6hkjdZRNylhPfyLHmD+2TCJT+4GrRxJ7NaozxW1EjE4jIl2J+lnuDbNKGaBDzGz24oOd45Zr+hz+cIVvwL8N27spBlyjLAqohu/fZ7stRpkzEAVvmApti/vE80cf3fooHN3x/34irTK9kowZe3EfBWfjoHw6v6nvPeYS9Tm2RdgXi4uWe+h0ZXXZ7xqtcHg6MsyX7NzfKzlia3S5+FDrY3GzUWYXrBzbq2Dt6Dd+MqEWz1L+/QhTunhyfZEfIAAA=" alt="" aria-hidden="true" width="18" height="18" style="display:block;width:18px;height:18px;object-fit:contain;flex-shrink:0;pointer-events:none;">
                    Ajustes
                </button>
            </div>

            <section data-section="analysis" role="tabpanel" id="chess-assist-section-analysis" aria-labelledby="chess-assist-tab-analysis">
            <div style="background:#101010;border:1px solid #242424;border-radius:10px;padding:10px;">
                <div style="color:#999;font-size:10px;letter-spacing:.7px;text-transform:uppercase;margin-bottom:8px;">Melhor jogada</div>
                <div data-hint>
                Aguardando tabuleiro...
                </div>
                <div data-mate-status role="status" aria-live="polite" style="display:none;margin-top:8px;padding:7px 8px;background:#191919;border:1px solid #383838;border-radius:6px;color:#eee;font-size:12px;font-weight:600;line-height:1.4;"></div>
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

            <section data-section="openings" role="tabpanel" id="chess-assist-section-openings" aria-labelledby="chess-assist-tab-openings" style="display:none;">
                <div style="background:#101010;border:1px solid #242424;border-radius:10px;padding:10px;">
                    <div style="display:flex;align-items:center;justify-content:space-between;gap:6px;margin-bottom:8px;">
                        <span data-library-label style="font-size:11px;color:#aaa;letter-spacing:.4px;">ABERTURAS · BRANCAS</span>
                        <span data-opening-count style="font:10px system-ui,sans-serif;color:#888;">—</span>
                    </div>
                    <div data-opening-selected style="display:none;margin-bottom:9px;padding:8px;background:#181818;border:1px solid #333;border-radius:7px;">
                        <div style="display:flex;align-items:flex-start;gap:6px;">
                            <div data-opening-title style="flex:1;min-width:0;font-size:12px;color:#eee;font-weight:600;overflow-wrap:anywhere;"></div>
                            <button type="button" data-opening-clear data-opening-action title="Desativar abertura" aria-label="Desativar abertura">×</button>
                        </div>
                        <div data-opening-pgn style="font-size:11px;line-height:1.5;color:#aaa;margin-top:6px;overflow-wrap:anywhere;max-height:80px;overflow:auto;"></div>
                        <div data-opening-variants style="font-size:10px;color:#999;margin-top:6px;"></div>
                        <div data-opening-status style="font-size:11px;color:#ddd;margin-top:7px;line-height:1.4;"></div>
                    </div>
                    <div data-library-help style="font-size:11px;color:#999;line-height:1.4;margin-bottom:8px;">Escolha uma família. As variantes se adaptam à posição.</div>
                    <input type="search" data-opening-search placeholder="Nome ou código ECO..." aria-label="Pesquisar aberturas" autocomplete="off" spellcheck="false">
                    <div data-opening-results style="max-height:235px;overflow-y:auto;margin-top:6px;scrollbar-width:thin;scrollbar-color:#333 #101010;"></div>
                    <button type="button" data-opening-more data-opening-action style="display:none;width:100%;margin-top:6px;">Mostrar mais</button>
                    <button type="button" data-opening-retry data-opening-action style="display:none;width:100%;margin-top:6px;">Tentar novamente</button>
                    <div style="font-size:10px;color:#777;margin-top:8px;">Base Lichess · CC0 · nomes ECO originais</div>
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
                <label id="chess-assist-level-label" for="chess-assist-level-trigger" style="color:#bbb;font-size:12px;">Nível</label>
                <select id="chess-assist-depth" data-depth hidden aria-hidden="true" tabindex="-1" style="display:none;">
                    <option value="15">Máximo</option>
                    <option value="14">Mestre</option>
                    <option value="12">Profissional</option>
                    <option value="8">Intermediário</option>
                    <option value="5">Normal</option>
                    <option value="1">Iniciante</option>
                </select>
                <div data-level-wrap style="display:flex;flex-direction:column;gap:5px;">
                    <button type="button" id="chess-assist-level-trigger" data-level-trigger aria-haspopup="listbox" aria-expanded="false" aria-controls="chess-assist-level-list" aria-labelledby="chess-assist-level-label chess-assist-level-value">
                        <span id="chess-assist-level-value" data-level-value>Profissional</span>
                        <svg data-level-chevron width="15" height="15" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.7" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="m6 9 6 6 6-6"/></svg>
                    </button>
                    <div id="chess-assist-level-list" data-level-list role="listbox" aria-labelledby="chess-assist-level-label" hidden style="display:none;">
                    <button type="button" role="option" data-level-option="15" aria-selected="false" tabindex="-1"><span>Máximo</span><svg width="13" height="13" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="m5 12 4 4L19 6"/></svg></button>
                    <button type="button" role="option" data-level-option="14" aria-selected="false" tabindex="-1"><span>Mestre</span><svg width="13" height="13" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="m5 12 4 4L19 6"/></svg></button>
                    <button type="button" role="option" data-level-option="12" aria-selected="false" tabindex="-1"><span>Profissional</span><svg width="13" height="13" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="m5 12 4 4L19 6"/></svg></button>
                    <button type="button" role="option" data-level-option="8" aria-selected="false" tabindex="-1"><span>Intermediário</span><svg width="13" height="13" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="m5 12 4 4L19 6"/></svg></button>
                    <button type="button" role="option" data-level-option="5" aria-selected="false" tabindex="-1"><span>Normal</span><svg width="13" height="13" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="m5 12 4 4L19 6"/></svg></button>
                    <button type="button" role="option" data-level-option="1" aria-selected="false" tabindex="-1"><span>Iniciante</span><svg width="13" height="13" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="m5 12 4 4L19 6"/></svg></button>
                    </div>
                </div>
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
    const libraryTabLabel = panel.querySelector("[data-library-tab-label]");
    const libraryLabel = panel.querySelector("[data-library-label]");
    const libraryHelp = panel.querySelector("[data-library-help]");
    const openingVariants = panel.querySelector("[data-opening-variants]");
    const openingSearch = panel.querySelector("[data-opening-search]");
    const openingResults = panel.querySelector("[data-opening-results]");
    const openingCount = panel.querySelector("[data-opening-count]");
    const openingSelected = panel.querySelector("[data-opening-selected]");
    const openingTitle = panel.querySelector("[data-opening-title]");
    const openingPgn = panel.querySelector("[data-opening-pgn]");
    const openingStatus = panel.querySelector("[data-opening-status]");
    const openingMore = panel.querySelector("[data-opening-more]");
    const openingRetry = panel.querySelector("[data-opening-retry]");
    const openingClear = panel.querySelector("[data-opening-clear]");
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
    const mateStatus = panel.querySelector("[data-mate-status]");
    const review = panel.querySelector("[data-review]");
    const comment = panel.querySelector("[data-comment]");
    const button = panel.querySelector("[data-switch]");
    const knob = button.firstElementChild;
    const difficulty = panel.querySelector("[data-depth]");
    difficulty.value = depth;
    const levelWrap = panel.querySelector("[data-level-wrap]");
    const levelTrigger = panel.querySelector("[data-level-trigger]");
    const levelList = panel.querySelector("[data-level-list]");
    const levelValue = panel.querySelector("[data-level-value]");
    const levelOptions = [...panel.querySelectorAll("[data-level-option]")];
    function syncLevelDropdown() {
        levelValue.textContent = levels[difficulty.value] || levels[depth];
        for (const el of levelOptions) el.setAttribute("aria-selected",String(el.dataset.levelOption===difficulty.value));
    }
    function setLevelOpen(open, focus = false, reposition = true) {
        const r = panel.getBoundingClientRect();
        levelTrigger.setAttribute("aria-expanded",String(open));
        levelList.hidden = !open;
        levelList.style.display = open ? "block" : "none";
        if (open && focus) (levelOptions.find(el=>el.dataset.levelOption===difficulty.value)||levelOptions[0]).focus();
        if (!open && focus) levelTrigger.focus();
        if (reposition) movePanel(r.left,r.top);
    }
    function chooseLevel(el) {
        difficulty.value = el.dataset.levelOption;
        syncLevelDropdown();
        setLevelOpen(false,true);
        difficulty.dispatchEvent(new Event("change"));
    }
    levelTrigger.onclick = () => setLevelOpen(levelList.hidden);
    levelTrigger.onkeydown = e => {
        if (!["ArrowDown","ArrowUp"].includes(e.key)) return;
        e.preventDefault();
        setLevelOpen(true,true);
    };
    for (const el of levelOptions) {
        el.onclick = () => chooseLevel(el);
        el.onkeydown = e => {
            if (e.key==="Escape") {e.preventDefault();setLevelOpen(false,true);return;}
            if (e.key==="Tab") {setLevelOpen(false);return;}
            if (!["ArrowDown","ArrowUp","Home","End"].includes(e.key)) return;
            e.preventDefault();
            const i = levelOptions.indexOf(el);
            const next = e.key==="Home" ? 0 : e.key==="End" ? levelOptions.length-1 : (i+(e.key==="ArrowDown"?1:-1)+levelOptions.length)%levelOptions.length;
            levelOptions[next].focus();
        };
    }
    function dismissLevelDropdown(e) {
        if (!levelList.hidden && !levelWrap.contains(e.target)) setLevelOpen(false,false,false);
    }
    function escapeLevelDropdown(e) {
        if (e.key==="Escape" && !levelList.hidden) setLevelOpen(false,levelWrap.contains(document.activeElement));
    }
    document.addEventListener("pointerdown",dismissLevelDropdown,true);
    panel.addEventListener("keydown",escapeLevelDropdown);
    syncLevelDropdown();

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
        if (name !== "settings") setLevelOpen(false,false,false);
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
        if (name==="openings") loadOpenings();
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
        if (minimized) setLevelOpen(false,false,false);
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

    const openingController = new AbortController();
    let openingCatalog = null;
    let openingLoading = false;
    let openingChoice = null;
    let openingPositions = new Map();
    let librarySide = null;
    let libraryGroups = {w:[],b:[]};
    let libraryFirstMove = null;
    let librarySelectionKey = "";
    let openingLimit = 30;
    let openingStatusKey = "";
    let savedOpening = {w:null,b:null};
    try { const saved=JSON.parse(localStorage.getItem("chessAssistRepertoire")||"null"); if(saved&&typeof saved==="object") savedOpening={w:saved.w||null,b:saved.b||null}; } catch {}
    const openingId = entry => entry.slice(0,2).concat(entry[3]).join("|");
    const normalizeOpening = value => String(value).normalize("NFD").replace(/[\u0300-\u036f]/g,"").toLowerCase();
    const openingAliases = [
        ["sicilian","siciliana"],["french","francesa"],["caro-kann","caro kann"],
        ["ruy lopez","espanhola"],["italian","italiana"],["queen's gambit","gambito da dama"],
        ["king's gambit","gambito do rei"],["king's indian","india do rei"],["queen's indian","india da dama"],
        ["english opening","inglesa"],["scandinavian","escandinava"],["london","londres"],
        ["vienna","viena"],["scotch","escocesa"],["dutch","holandesa"],["pirc","pirc"],
        ["alekhine","alekhine"],["petrov","petroff"],["four knights","quatro cavalos"],
        ["two knights","dois cavalos"],["bird","bird"],["reti","reti"],["grunfeld","grunfeld"],
        ["benoni","benoni"],["slav","eslava"],["catalan","catala"],["opening","abertura"],
        ["defense","defesa"],["gambit","gambito"],["variation","variante"]
    ];
    function searchKey(entry) {
        const name = normalizeOpening(entry[1]);
        return normalizeOpening(entry[0]+" "+entry[1]+" "+entry[2])+" "+openingAliases.filter(([en])=>name.includes(en)).map(([,pt])=>pt).join(" ");
    }
    function familyName(name) {
        let base=name.split(":")[0].replace(/, with .*$/i,"").replace(/ (Accepted|Declined)$/i,"");
        if(base==="Vienna Gambit") base="Vienna Game";
        if(base==="Polish Opening, with d5") base="Polish Opening";
        return base;
    }
    function makeLibraries(entries) {
        const families=new Map(), replies=new Map(), whiteMoves=new Map();
        function addTo(map,key,entry) {
            if(!map.has(key)) map.set(key,[]);
            map.get(key).push(entry);
        }
        for(const {entry} of entries) {
            const moves=entry[3].split(" ");
            addTo(families,familyName(entry[1]),entry);
            addTo(whiteMoves,moves[0],entry);
            if(moves[1]) addTo(replies,moves[0]+" "+moves[1],entry);
        }
        const groups={w:[],b:[]};
        function make(name,lines,side,id) {
            const eligibleLines=lines.filter(e=>e[3].split(" ").length>=(side==="w"?1:2));
            if(!eligibleLines.length) return;
            const root=eligibleLines.reduce((a,b)=>a[3].split(" ").length<=b[3].split(" ").length?a:b);
            const first=new Set(eligibleLines.map(e=>e[3].split(" ")[0]));
            const search=normalizeOpening(name+" "+eligibleLines.map(e=>searchKey(e)).join(" "));
            groups[side].push({id,name,root,lines:eligibleLines,first,search,side});
        }
        const blackNames=/defense|countergambit|^(eng(l|le)und gambit|benko gambit|duras gambit|elephant gambit|latvian gambit|slav indian|queen's indian accelerated)$/i;
        for(const [name,lines] of families) {
            if(!blackNames.test(name)) make(name,lines,"w","family:"+name);
            else make(name,lines,"b","family:"+name);
        }
        for(const [first,lines] of whiteMoves) make("Primeiro lance "+first.slice(0,2)+" → "+first.slice(2),lines,"w","first:"+first);
        for(const [reply,lines] of replies) {
            const [w,b]=reply.split(" ");
            make("Contra "+w.slice(2)+" · responder "+b.slice(0,2)+" → "+b.slice(2),lines,"b","reply:"+reply);
        }
        for(const side of ["w","b"]) groups[side].sort((a,b)=>Number(a.id.startsWith("family:"))===Number(b.id.startsWith("family:"))?b.lines.length-a.lines.length:Number(b.id.startsWith("family:"))-Number(a.id.startsWith("family:")));
        return groups;
    }
    function renderOpeningList() {
        if(!openingCatalog) return;
        const terms=normalizeOpening(openingSearch.value).trim().split(/\s+/).filter(Boolean);
        const groups=librarySide?libraryGroups[librarySide]:[];
        const matches=groups.filter(o=>(librarySide!=="b"||!libraryFirstMove||o.first.has(libraryFirstMove))&&terms.every(t=>o.search.includes(t)));
        openingCount.textContent=matches.length.toLocaleString("pt-BR")+" famílias";
        openingResults.replaceChildren();
        for(const group of matches.slice(0,openingLimit)) {
            const el=document.createElement("button");
            el.type="button";
            el.setAttribute("data-opening-entry","");
            el.setAttribute("aria-pressed",String(openingChoice?.id===group.id));
            const eco=document.createElement("span");
            eco.textContent=group.root[0];
            eco.style.cssText="font:10px monospace;color:#999;background:#292929;border-radius:4px;padding:3px 4px;flex-shrink:0;";
            const name=document.createElement("span");
            name.style.cssText="line-height:1.4;overflow-wrap:anywhere;min-width:0;";
            const title=document.createElement("span");title.textContent=group.name;
            const count=document.createElement("span");count.textContent=group.lines.length+" linhas";count.style.cssText="display:block;color:#888;font-size:10px;margin-top:2px;";
            name.append(title,count);el.append(eco,name);
            el.onclick=()=>chooseOpening(group);
            openingResults.append(el);
        }
        if(!matches.length) openingResults.textContent=librarySide?"Nenhuma família disponível para esta busca.":"Aguardando identificação da sua cor...";
        openingMore.style.display=matches.length>openingLimit?"block":"none";
    }

    function openingKey(cells,turn,rights,ply) {
        return cells+"|"+turn+"|"+(rights||"-")+"|"+ply;
    }
    function replayOpening(entry) {
        const b=[..."rnbqkbnrpppppppp"+".".repeat(32)+"PPPPPPPPRNBQKBNR"];
        let turn="w",rights="KQkq",ep="-";
        const states=[];
        const moves=entry[3].split(" ");
        const rookRights={0:"q",7:"k",56:"Q",63:"K"};
        for(let ply=0;ply<moves.length;ply++) {
            const m=moves[ply],f=index(m.slice(0,2)),t=index(m.slice(2,4));
            if(f<0||t<0||color(b[f])!==turn) throw Error("Invalid opening line");
            const p=b[f],kind=p.toLowerCase(),target=b[t];
            const enPassant=kind==="p"&&f%8!==t%8&&target===".";
            states.push({key:openingKey(b.join(""),turn,rights,ply),move:m,ep:enPassant?ep:null});
            if(p==="K") rights=rights.replace(/[KQ]/g,"");
            if(p==="k") rights=rights.replace(/[kq]/g,"");
            if(kind==="r"&&rookRights[f]) rights=rights.replace(rookRights[f],"");
            if(target.toLowerCase()==="r"&&rookRights[t]) rights=rights.replace(rookRights[t],"");
            b[f]=".";
            b[t]=m[4]?(turn==="w"?m[4].toUpperCase():m[4]):p;
            if(enPassant) b[t+(turn==="w"?8:-8)]=".";
            if(kind==="k"&&Math.abs(t-f)===2) {
                const rf=t>f?f+3:f-4,rt=t>f?f+1:f-1;
                b[rt]=b[rf];b[rf]=".";
            }
            ep=kind==="p"&&Math.abs(t-f)===16?squares[(f+t)/2]:"-";
            turn=turn==="w"?"b":"w";
        }
        states.push({key:openingKey(b.join(""),turn,rights,moves.length),move:null,ep:null});
        return states;
    }
    function chooseOpening(group,persist=true,refresh=true) {
        if(group&&group.side!==librarySide) return;
        const positions=new Map();
        if(group) for(const entry of group.lines) {
            for(const state of replayOpening(entry)) {
                if(!positions.has(state.key)) positions.set(state.key,[]);
                positions.get(state.key).push({move:state.move,ep:state.ep,entry});
            }
        }
        openingChoice=group;
        openingPositions=positions;
        openingStatusKey="";
        if(persist&&librarySide) {
            savedOpening[librarySide]=group?.id||null;
            try {localStorage.setItem("chessAssistRepertoire",JSON.stringify(savedOpening));} catch {}
        }
        openingSelected.style.display=group?"block":"none";
        openingTitle.textContent=group?group.name:"";
        openingPgn.textContent=group?group.root[2]:"";
        openingVariants.textContent=group?group.lines.length+" linhas no catálogo":"";
        openingStatus.textContent=group?"Aguardando posição...":"";
        renderedKey=null;
        hideMarkers();
        renderOpeningList();
        if(refresh&&active) tick();
        if(refresh) resize();
    }
    function updateLibrary(side,fen) {
        const next=side==="w"||side==="b"?side:null;
        let first=libraryFirstMove;
        if(!fen||next!==librarySide) first=null;
        if(fen) {
            const p=parse(fen);
            if(p.ply===0) first=null;
            if(p.ply===1) first=actualMove("rnbqkbnr/pppppppp/8/8/8/8/PPPPPPPP/RNBQKBNR w KQkq - 0 1",fen);
        }
        const key=String(next)+"|"+String(first);
        if(librarySelectionKey===key) return;
        const changed=next!==librarySide;
        librarySide=next;libraryFirstMove=first;librarySelectionKey=key;
        libraryTabLabel.textContent=next==="b"?"Defesas":"Aberturas";
        libraryLabel.textContent=next==="b"?"DEFESAS · PRETAS":next==="w"?"ABERTURAS · BRANCAS":"BIBLIOTECA ECO";
        libraryHelp.textContent=next==="b"?"Escolha uma defesa. As opções acompanham a primeira jogada das brancas.":next==="w"?"Escolha uma abertura. As variantes seguem os lances do adversário.":"Aguardando identificação da sua cor...";
        openingSearch.placeholder=next==="b"?"Pesquisar defesa ou ECO...":"Pesquisar abertura ou ECO...";
        openingSearch.disabled=!next;
        openingLimit=30;
        if(changed) {
            openingSearch.value="";
            const saved=next&&libraryGroups[next].find(g=>g.id===savedOpening[next]);
            chooseOpening(saved||null,false,false);
        } else renderOpeningList();
    }
    async function loadOpenings() {
        if(openingCatalog||openingLoading||!active) return;
        openingLoading=true;
        openingResults.textContent="Carregando catálogo...";
        openingRetry.style.display="none";
        try {
            const res=await fetch("https://raw.githubusercontent.com/vythzo/things/main/chess/openings.json",{signal:openingController.signal});
            if(!res.ok) throw Error("HTTP "+res.status);
            const data=await res.json();
            if(!active) return;
            if(!Array.isArray(data.entries)||!data.entries.length) throw Error("Invalid catalog");
            openingCatalog=data.entries.filter(e=>Array.isArray(e)&&e.length===4&&/^[A-E]\d\d$/.test(e[0])&&typeof e[1]==="string"&&typeof e[2]==="string"&&typeof e[3]==="string"&&/^[a-h][1-8][a-h][1-8][qrbn]?(?: [a-h][1-8][a-h][1-8][qrbn]?)*$/.test(e[3])).map(entry=>({entry,search:searchKey(entry)}));
            libraryGroups=makeLibraries(openingCatalog);
            const saved=librarySide&&libraryGroups[librarySide].find(g=>g.id===savedOpening[librarySide]);
            if(saved) chooseOpening(saved,false);
            else renderOpeningList();
        } catch(e) {
            if(!active) return;
            openingCatalog=null;openingResults.textContent="Não foi possível carregar o catálogo.";
            openingRetry.style.display="block";
        } finally {openingLoading=false;}
    }
    openingSearch.oninput=()=>{openingLimit=30;renderOpeningList();};
    openingMore.onclick=()=>{openingLimit+=30;renderOpeningList();};
    openingRetry.onclick=loadOpenings;
    openingClear.onclick=()=>chooseOpening(null);
    function bookFor(fen) {
        if(!openingChoice||openingChoice.side!==librarySide) return null;
        const p=fen?parse(fen):null;
        const fields=fen?fen.split(/\s+/):[];
        const rights="KQkq".split("").filter(c=>(fields[2]||"").includes(c)).join("");
        const states=p?(openingPositions.get(openingKey(p.cells,p.turn,rights,p.ply))||[]).filter(o=>!o.ep||o.ep===fields[3]):[];
        const options=new Map();
        for(const o of states) if(o.move) {
            if(!options.has(o.move)) options.set(o.move,[]);
            options.get(o.move).push(o);
        }
        let message,move=null;
        if(!fen) message="Aguardando tabuleiro...";
        else if(finished) message="Partida encerrada.";
        else if(!states.length) message="Fora das variantes · Stockfish ativo.";
        else if(!options.size) message="Linha concluída · Stockfish ativo.";
        else if(p.turn!==librarySide) message="Aguardando resposta do adversário...";
        else {
            const best=cache.get(fen)?.move;
            const chosen=options.has(best)?best:[...options.keys()].sort((a,b)=>options.get(b).length-options.get(a).length||a.localeCompare(b))[0];
            move=chosen;
            message="Lance "+(p.ply+1)+" · "+move.slice(0,2)+" → "+move.slice(2,4);
        }
        const candidates=move?options.get(move):states;
        const sample=candidates?.reduce((a,b)=>!a||b.entry[3].split(" ").length<a.entry[3].split(" ").length?b:a,null);
        const variant=sample?sample.entry[1]:"";
        const variantText=states.length?states.length+" linhas compatíveis · "+options.size+" continuações":openingChoice.lines.length+" linhas no catálogo";
        const statusKey=message+"|"+variant+"|"+variantText;
        if(statusKey!==openingStatusKey) {
            openingStatusKey=statusKey;openingStatus.textContent=message;
            openingVariants.textContent=variantText;
            openingPgn.textContent=sample?variant+" · "+sample.entry[2]:openingChoice.root[2];
        }
        return move;
    }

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
        syncLevelDropdown();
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

    function drawMateStatus(data) {
        let source = data;
        let prior = false;
        if (ownOnly && current && !eligible(current) && previous &&
            parse(previous).turn===ownSide && parse(current).ply===parse(previous).ply+1) {
            source = cache.get(previous);
            prior = true;
        }
        const mate = source?.mate == null ? NaN : Number(source.mate);
        const visible = !finished && Boolean(current) && Number.isInteger(mate) && mate!==0;
        const message = visible ? (prior ? "Previsão anterior: " : "")+"Mate em "+mate : "";
        if (mateStatus.textContent!==message) mateStatus.textContent=message;
        mateStatus.style.display = visible ? "block" : "none";
        mateStatus.style.fontWeight = prior ? "400" : "600";
        mateStatus.title = prior ? "Última previsão na sua vez; ainda não recalculada após o seu lance." : "Previsão de mate do motor para a posição atual.";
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
            data.book ? (librarySide==="b"?"Defesa · ":"Abertura · ")+openingChoice.root[0] : "Avaliação: "+(data.evaluation??"—");

        if (data.book || data.mate==null || !Number.isInteger(Number(data.mate)) || Number(data.mate)===0) hint.append(info);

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
        if (!active || !document.body) return;

        // Keep the same panel and markers when the site replaces DOM nodes.
        let remounted = false;
        for (const el of [panel, origin, dest]) {
            if (!el.isConnected || el.parentNode !== document.body) {
                document.body.append(el);
                remounted = true;
            }
        }
        if (remounted) {
            hideMarkers();
            renderedKey = null;
            resize();
        }

        const board = getBoard();
        const fen = getFen(board);

        if (!board || !fen) {
            updateLibrary(null,null);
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
            drawMateStatus(null);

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

        if (newGame) {resetGame();libraryFirstMove=null;librarySelectionKey="";}

        lastPath = location.pathname;
        lastGame = board.game;
        lastPly = ply;

        const side = playerSide(board);
        if (ownSide!==null && ownSide!==side) {
            clearComment();
            if (ownOnly) { cancelPending(); queue.length = 0; renderedKey = null; }
        }
        ownSide = side;
        updateLibrary(side,fen);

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

        drawMateStatus(data);
        const bookMove = bookFor(current);
        const displayData = bookMove ? {move:bookMove,book:true} : data;
        const renderKey =
            (bookMove||"")+"|"+current+"|"+
            Boolean(data)+"|"+
            Boolean(previous&&cache.has(previous))+
            "|"+finished;

        if (renderKey!==renderedKey) {
            renderedKey = renderKey;

            drawHint(board,displayData);
            if (!ownOnly) drawReview();
        }

        if (
            !finished &&
            indicator &&
            eligible(current) &&
            displayData?.move
        ) {
            mark(
                board,
                displayData.move.slice(0,2),
                origin
            );

            mark(
                board,
                displayData.move.slice(2,4),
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
        openingController.abort();
        clearInterval(timer);
        document.removeEventListener("pointerdown",dismissLevelDropdown,true);

        window.removeEventListener(
            "resize",resize
        );

        [panel,origin,dest].forEach(
            e=>e.remove()
        );
    };

    close.onclick = window.chessAssistStop;

    tick();
    if(savedOpening.w||savedOpening.b) loadOpenings();
})();
