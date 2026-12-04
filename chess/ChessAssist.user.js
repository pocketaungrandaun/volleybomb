// ==UserScript==
// @name         ChessAssist — carregador
// @namespace    https://github.com/vythzo/things
// @version      1.0.0
// @description  Carrega o ChessAssist em páginas de estudo e treino.
// @match        https://www.chess.com/*
// @match        https://chess.com/*
// @run-at       document-idle
// @grant        none
// @noframes
// @updateURL    https://raw.githubusercontent.com/vythzo/things/main/chess/ChessAssist.user.js
// @downloadURL  https://raw.githubusercontent.com/vythzo/things/main/chess/ChessAssist.user.js
// ==/UserScript==

(() => {
    "use strict";
    const url = "https://raw.githubusercontent.com/vythzo/things/main/chess/ChessAssist.js";
    let loading = false;
    let started = false;
    const allowed = () => /^\/(analysis|practice|play\/computer|bots|lessons)(\/|$)/i.test(location.pathname);
    async function start() {
        if (!allowed()) {
            if (started) { window.chessAssistStop?.(); started = false; }
            return;
        }
        if (loading || started) return;
        loading = true;
        try {
            const response = await fetch(url, {cache:"no-cache"});
            if (!response.ok) throw Error("HTTP " + response.status);
            const source = await response.text();
            if (!allowed()) return;
            (0,eval)(source);
            started = true;
        } catch (error) {
            console.error("[ChessAssist] Falha ao carregar:", error);
        } finally { loading = false; }
    }
    let previous = location.href;
    setInterval(() => {
        if (location.href !== previous) {
            previous = location.href;
            start();
        }
    }, 1000);
    start();
})();