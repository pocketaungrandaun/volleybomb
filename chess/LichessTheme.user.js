// ==UserScript==
// @name         Lichess — Meu tema Chess.com
// @namespace    local.chess-theme-transfer
// @version      1.4.0
// @description  Carregador do tema Chess.com, atualizado pelo GitHub.
// @match        https://lichess.org/*
// @match        https://www.chess.com/*
// @match        https://chess.com/*
// @run-at       document-idle
// @grant        GM_addStyle
// @grant        GM_getValue
// @grant        GM_setValue
// @grant        GM_addValueChangeListener
// @grant        GM_registerMenuCommand
// @grant        GM_xmlhttpRequest
// @connect      images.chesscomfiles.com
// @connect      assets-themes.chess.com
// @connect      www.chess.com
// @connect      chess.com
// @connect      www.chesscomfiles.com
// @connect      chesscomfiles.com
// @noframes
// @connect      raw.githubusercontent.com
// @updateURL    https://raw.githubusercontent.com/vythzo/things/main/chess/LichessTheme.user.js
// @downloadURL  https://raw.githubusercontent.com/vythzo/things/main/chess/LichessTheme.user.js
// ==/UserScript==

(() => {
  'use strict';
  const url = "https://raw.githubusercontent.com/vythzo/things/main/chess/LichessTheme.js";
  const cacheKey = 'myChessTheme_remoteSource_v1';
  function run(source) {
    if (typeof source !== 'string' || !source.trim().startsWith('(() => {')) throw new Error('Código remoto inválido.');
    eval(source);
  }
  let completed = false;
  function fallback(error) {
    if (completed) return;
    completed = true;
    console.warn('[Chess.com Theme] Falha de atualização:', error);
    const cached = GM_getValue(cacheKey, null);
    if (cached) {
      try { run(cached); return; } catch(e) { console.error('[Chess.com Theme]', e); }
    }
    alert('Não foi possível carregar o tema do GitHub. Recarregue a página e confira a conexão.');
  }
  GM_xmlhttpRequest({
    method: 'GET',
    url: url + '?t=' + Date.now(),
    timeout: 15000,
    anonymous: true,
    onload(r) {
      if (completed) return;
      if (r.status !== 200) { fallback('HTTP ' + r.status); return; }
      try { run(r.responseText); GM_setValue(cacheKey, r.responseText); completed = true; }
      catch (e) { fallback(e); }
    },
    onerror: fallback,
    ontimeout: fallback
  });
})();
