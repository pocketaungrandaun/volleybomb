(() => {
  'use strict';
  const KEY = 'myChessTheme_v1';
  const CDN = 'https://images.chesscomfiles.com/chess-themes/pieces/neo/150/';
  const roles = {p:'pawn',n:'knight',b:'bishop',r:'rook',q:'queen',k:'king'};
  const codes = ['w','b'].flatMap(c=>Object.keys(roles).map(p=>c+p));
  // Light board: exact solid square colors sampled from the supplied reference.
  const LIGHT_BOARD = 'data:image/svg+xml,'+encodeURIComponent('<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 8 8" shape-rendering="crispEdges"><defs><pattern id="squares" width="2" height="2" patternUnits="userSpaceOnUse"><rect width="2" height="2" fill="#d9d9d9"/><path d="M1 0h1v1H1zM0 1h1v1H0z" fill="#a9a9a9"/></pattern></defs><rect width="8" height="8" fill="url(#squares)"/></svg>');
  const defaults = () => ({board:LIGHT_BOARD, pieces:Object.fromEntries(codes.map(c=>[c,CDN+c+'.png']))});
  const getTheme = () => {const saved=GM_getValue(KEY,null);return {...defaults(),...(saved||{}),pieces:{...defaults().pieces,...(saved?.pieces||{})}};};
  const isLichess = location.hostname === 'lichess.org';
  const FALLBACK_BOARD = LIGHT_BOARD;
  const LIGHT_GRADIENT = 'conic-gradient(#a9a9a9 0deg 90deg,#d9d9d9 90deg 180deg,#a9a9a9 180deg 270deg,#d9d9d9 270deg 360deg)';
  const LIGHT_MIGRATION_KEY = 'myChessTheme_lightPreset_20261204';
  if (isLichess && !GM_getValue(LIGHT_MIGRATION_KEY,false)) {
    const previous = getTheme();
    GM_setValue('myChessTheme_previousBoard',previous.board);
    GM_setValue(KEY,{...previous,board:LIGHT_BOARD});
    GM_setValue(LIGHT_MIGRATION_KEY,true);
  }
  const imgCache = new Map();
  let style, status;
  const originalBoardBackgrounds = new WeakMap();
  function enforceLightBoard() {
    const light = getTheme().board === LIGHT_BOARD || !getTheme().board;
    for (const board of document.querySelectorAll('cg-board')) {
      if (light) {
        if (!originalBoardBackgrounds.has(board)) originalBoardBackgrounds.set(board, ['background-image','background-size','background-position','background-repeat','background-color'].map(p=>[p,board.style.getPropertyValue(p),board.style.getPropertyPriority(p)]));
        const props = {'background-image':LIGHT_GRADIENT,'background-size':'25% 25%','background-position':'0 0','background-repeat':'repeat','background-color':'#d9d9d9'};
        for (const [p,v] of Object.entries(props)) if(board.style.getPropertyValue(p)!==v || board.style.getPropertyPriority(p)!=='important') board.style.setProperty(p,v,'important');
      } else if (originalBoardBackgrounds.has(board)) {
        for (const [p,v,priority] of originalBoardBackgrounds.get(board)) { if(v)board.style.setProperty(p,v,priority);else board.style.removeProperty(p); }
        originalBoardBackgrounds.delete(board);
      }
    }
  }
  const setStatus = message => {if(!status){status=document.createElement('div');status.id='my-chess-theme-status';status.style.cssText='position:fixed;bottom:12px;right:12px;z-index:2147483647;background:#151515;color:white;border:1px solid #444;border-radius:7px;padding:8px 12px;font:12px Arial;pointer-events:none;';document.body.append(status);}status.textContent=message;clearTimeout(setStatus.timer);setStatus.timer=setTimeout(()=>{status?.remove();status=null;},6500);};
  const urlFromCss = s => /url\(\s*(?:"([^"]*)"|'([^']*)'|([^)]*))\s*\)/i.exec(s||'')?.slice(1).find(x=>x!=null)?.trim() || null;
  const absolute = u => {try {return new URL(u,location.href).href;} catch{return null;}};
  const valid = u => typeof u==='string' && /^(https?:\/\/|data:image\/|blob:)/i.test(u);
  const imageOf = el => {
    if (!el) return null;
    if(el.tagName==='IMG' && el.currentSrc) return el.currentSrc;
    for(const pseudo of [null,'::before','::after']) {
      const css=getComputedStyle(el,pseudo);
      const u=urlFromCss(css.backgroundImage);
      if(u && valid(absolute(u))) return absolute(u);
    }
    const img=el.querySelector?.('img');
    return img?.currentSrc || null;
  };
  const dataUrl = blob => new Promise((resolve,reject)=>{const r=new FileReader();r.onload=()=>resolve(r.result);r.onerror=reject;r.readAsDataURL(blob);});
  async function portable(u) {
    if(!u || u.startsWith('data:')) return u;
    if(u.startsWith('blob:')) return dataUrl(await (await fetch(u)).blob());
    // Embed images where possible, so Lichess does not need third-party requests.
    try {
      const blob=await new Promise((resolve,reject)=>GM_xmlhttpRequest({method:'GET',url:u,responseType:'blob',timeout:12000,onload:r=>r.status>=200&&r.status<300&&r.response&&r.response.size>0&&(!r.response.type||r.response.type.startsWith('image/'))?resolve(r.response.type?r.response:new Blob([r.response],{type:/\.svg(?:\?|$)/i.test(u)?'image/svg+xml':/\.webp(?:\?|$)/i.test(u)?'image/webp':'image/png'})):reject(Error('Imagem indisponível')),onerror:reject,ontimeout:reject}));
      return await dataUrl(blob);
    } catch {return u;}
  }
  const MARKERS_KEY = 'myChessComMarkers_v1';
  const markersEnabled = () => GM_getValue(MARKERS_KEY,true) !== false;
  function markerRules() {
    // Appearance only: Chessground still controls all legal moves and drawings.
    const board = 'html body cg-board';
    const shapes = ['html body .cg-shapes','html body .cg-shapes-below'];
    const rules = [
      `${board} square.last-move {background:rgba(255,255,0,.50) !important;box-shadow:none !important;}`,
      `${board} square.selected {background:rgba(255,255,0,.50) !important;box-shadow:inset 0 0 0 2px rgba(255,255,0,.35) !important;}`,
      `${board} square.check {background:radial-gradient(ellipse at center,rgba(255,0,0,.85) 0%,rgba(255,0,0,.55) 36%,rgba(255,0,0,.18) 64%,transparent 79%) !important;}`,
      `${board} square.move-dest {background:radial-gradient(circle at center,rgba(0,0,0,.22) 0 15%,transparent 16%) !important;box-shadow:none !important;}`,
      `${board} square.move-dest.oc {background:radial-gradient(circle at center,transparent 0 66%,rgba(0,0,0,.27) 67% 100%) !important;box-shadow:none !important;}`,
      `${board} square.move-dest:hover {background-color:rgba(0,0,0,.08) !important;}`,
      `${board} square.premove-dest {background:radial-gradient(circle at center,rgba(195,45,45,.30) 0 15%,transparent 16%) !important;}`,
      `${board} square.premove-dest.oc {background:radial-gradient(circle at center,transparent 0 66%,rgba(195,45,45,.35) 67% 100%) !important;}`,
      `${board} square.current-premove {background:rgba(220,50,50,.50) !important;}`,
      // Preserve visibility when a legal destination also marks the last move.
      `${board} square.last-move.move-dest {background-color:rgba(255,255,0,.50) !important;}`,
      `${board} square.selected.check {background:radial-gradient(ellipse at center,rgba(255,0,0,.85),transparent 80%),rgba(255,255,0,.32) !important;}`
    ];
    const colors = {'#15781B':'#f59b23','#882020':'#e53935','#003088':'#2878d7','#e68f00':'#f5cf38'};
    for(const [from,to] of Object.entries(colors)) {
      for(const root of shapes) {
        rules.push(`${root} line[stroke="${from}" i],${root} path[stroke="${from}" i],${root} polyline[stroke="${from}" i]{stroke:${to} !important;stroke-linecap:butt !important;}`);
        rules.push(`${root} marker [fill="${from}" i]{fill:${to} !important;}`);
        const circleColor=from==='#15781B'?'#e53935':to;
        rules.push(`${root} circle[stroke="${from}" i]{stroke:${circleColor} !important;}`);
      }
    }
    return rules;
  }
  function apply() {
    if(!isLichess) return;
    const t=getTheme();
    const rules=[];
    const cssUrl=u=>`url(${JSON.stringify(u)})`;
    const boardImage=imgCache.get(t.board||FALLBACK_BOARD)||t.board||FALLBACK_BOARD;
    const boardSelector="html body .cg-wrap cg-board,html body cg-board,html body[data-board] .is2d cg-board::before,html body[data-board] .cg-wrap cg-board::before,html body .is2d cg-board::before,html body cg-board::before";
    const light = t.board===LIGHT_BOARD || !valid(boardImage);
    if(light) {
      rules.push(`${boardSelector}{background:${LIGHT_GRADIENT} 0 0 / 25% 25% repeat #d9d9d9 !important;}`);
      rules.push('html body .cg-wrap cg-board::before,html body cg-board::before{background:none !important;opacity:0 !important;}');
    } else {
      rules.push(`${boardSelector}{background-image:${cssUrl(boardImage)} !important;background-size:100% 100% !important;background-position:center !important;background-repeat:no-repeat !important;}`);
    }
    for(const c of codes) {
      const original=t.pieces?.[c];const u=imgCache.get(original)||original;if(!valid(u))continue;
      const role=roles[c[1]], side=c[0]==='w'?'white':'black';
      rules.push(`html body .cg-wrap piece.${role}.${side},html body cg-board piece.${role}.${side},html body .cg-wrap .piece.${role}.${side},html body #promotion-choice piece.${role}.${side}{background-image:${cssUrl(u)} !important;background-size:contain !important;background-repeat:no-repeat !important;background-position:center !important;}`);
    }
    if(markersEnabled()) rules.push(...markerRules());
    if(!style||!style.isConnected){
      document.getElementById('my-chesscom-theme-css')?.remove();
      style=document.createElement('style');style.id='my-chesscom-theme-css';
      style.textContent=rules.join('\n');(document.head||document.documentElement).appendChild(style);
      if(!style.sheet){style.remove();style=GM_addStyle(rules.join('\n'));if(style)style.id='my-chesscom-theme-css';}
    } else style.textContent=rules.join('\n');
    enforceLightBoard();
  }
  // Look through open shadow roots as well as normal DOM.
  function deepElements(root, selector) {
    const result=[...root.querySelectorAll(selector)];
    for(const node of root.querySelectorAll('*')) if(node.shadowRoot) result.push(...deepElements(node.shadowRoot,selector));
    return result;
  }
  function findBoard(){
    return deepElements(document,'wc-chess-board,chess-board,.board,[data-board]').filter(el=>{
      const r=el.getBoundingClientRect();return r.width>150&&r.height>150&&Math.abs(r.width-r.height)<15;
    }).sort((a,b)=>Number(b.matches('wc-chess-board,chess-board'))-Number(a.matches('wc-chess-board,chess-board'))||b.clientWidth-a.clientWidth)[0];
  }
  function boardImageOf(board){
    const base=board.getBoundingClientRect(), found=[];
    const inspect=(el,rank)=>{
      if(!el||el.matches('.piece,[class*="piece-"]'))return;
      for(const pseudo of [null,'::before','::after']){
        const css=getComputedStyle(el,pseudo);
        const values=[css.backgroundImage,...Array.from(css).filter(k=>/^--.*board.*(?:image|background|texture|url)/i.test(k)).map(k=>css.getPropertyValue(k))];
        for(const value of values){
          const raw=urlFromCss(value);const u=raw&&absolute(raw);
          if(!valid(u)||/\/pieces\/|\/avatars?\/|\/icons?\//i.test(u))continue;
          const named=/\/boards?\/|board[-_.]/i.test(u);
          if(rank<0&&!named)continue;
          found.push({u,rank:rank+(named?100:0)});
        }
      }
      if(el.tagName==='IMG'){
        const u=el.currentSrc||el.src;
        if(valid(u)&&!/(?:pieces|avatar|icon)\//i.test(u))found.push({u,rank:rank+5+(/board/i.test(u)?100:0)});
      }
    };
    inspect(board,80);
    for(const el of deepElements(board,'[class*="board"],img,svg,canvas')){
      const r=el.getBoundingClientRect();
      if(r.width>=base.width*.9&&r.height>=base.height*.9&&r.width<=base.width*1.1&&r.height<=base.height*1.1)inspect(el,65);
    }
    if(board.shadowRoot)for(const el of deepElements(board.shadowRoot,'[class*="board"],img,svg,canvas,div')){
      const r=el.getBoundingClientRect();if(r.width>=base.width*.9&&r.height>=base.height*.9&&r.width<=base.width*1.1&&r.height<=base.height*1.1)inspect(el,60);
    }
    for(let el=board.parentElement,i=0;el&&i<4;el=el.parentElement,i++){
      const r=el.getBoundingClientRect();inspect(el,Math.abs(r.width-base.width)<10&&Math.abs(r.height-base.height)<10?40:-1);
    }
    return found.sort((a,b)=>b.rank-a.rank)[0]?.u||null;
  }
  async function capture(boardOnly=false) {
    const board=findBoard();
    if(!board){alert('Abra um tabuleiro do Chess.com, de preferência em análise, e tente novamente.');return;}
    const pieces={};
    if(!boardOnly){
      const sample=deepElements(board,'.piece,[class*="square-"] img');
      if(board.shadowRoot)sample.push(...deepElements(board.shadowRoot,'.piece,[class*="square-"] img'));
      for(const el of sample){
        const host=el.closest('.piece')||el;
        const code=[...host.classList].find(c=>/^[wb][pnbrqk]$/.test(c));
        const u=imageOf(host)||imageOf(el);
        if(code&&u)pieces[code]=u;
      }
      const example=Object.values(pieces).find(u=>/\/[wb][pnbrqk]\.(png|webp|svg)(?:\?|$)/i.test(u));
      if(example)for(const c of codes)if(!pieces[c])pieces[c]=example.replace(/\/[wb][pnbrqk](?=\.(?:png|webp|svg)(?:\?|$))/i,'/'+c);
    }
    const boardUrl=boardImageOf(board);
    const t=getTheme();
    let saved=0;
    const entries=await Promise.all(Object.entries(pieces).map(async ([c,u])=>[c,await portable(u)]));
    for(const [c,u] of entries)if(valid(u)){t.pieces[c]=u;saved++;}
    let boardSaved=false;
    if(boardUrl){
      const result=await portable(boardUrl);
      // Only save a usable image; do not claim a failed request worked.
      if(result&&result.startsWith('data:image/')){t.board=result;boardSaved=true;}
      else if(result&&!result.startsWith('blob:')){try{await new Promise((resolve,reject)=>{const img=new Image();img.onload=resolve;img.onerror=reject;img.src=result;});t.board=result;boardSaved=true;}catch{}}
    }
    GM_setValue(KEY,t);
    alert((boardOnly?'':`Peças: ${saved}/12.\n`)+(boardSaved?'Tabuleiro importado! Abra o Lichess.':'Tabuleiro não importado. Use a opção Importar imagem do tabuleiro para selecionar seu PNG/WebP original.'));
  }
  function importBoard(){
    const input=document.createElement('input');input.type='file';input.accept='image/*';
    input.onchange=async()=>{if(!input.files[0])return;const t=getTheme();t.board=await dataUrl(input.files[0]);GM_setValue(KEY,t);apply();alert('Tabuleiro salvo.');};input.click();
  }
  function importPieces(){
    const input=document.createElement('input');input.type='file';input.accept='image/*';input.multiple=true;
    input.onchange=async()=>{const t=getTheme();let n=0;for(const f of input.files){const c=f.name.split('.')[0].toLowerCase();if(codes.includes(c)){t.pieces[c]=await dataUrl(f);n++;}}GM_setValue(KEY,t);apply();alert(`${n}/12 peças importadas. Use nomes como wK.png, bP.webp e wN.png.`);};input.click();
  }
  if(!isLichess){GM_registerMenuCommand('Copiar meu tema atual do Chess.com',()=>capture().catch(e=>alert('Não foi possível copiar o tema: '+e.message)));GM_registerMenuCommand('Copiar somente o tabuleiro',()=>capture(true).catch(e=>alert('Não foi possível copiar o tabuleiro: '+e.message)));}
  GM_registerMenuCommand('Importar imagem do tabuleiro',importBoard);
  GM_registerMenuCommand('Importar PNG/WebP das peças',importPieces);
  GM_registerMenuCommand('Usar tabuleiro Light (cinza)',()=>{GM_setValue(KEY,{...getTheme(),board:LIGHT_BOARD});apply();setStatus('Tabuleiro Light aplicado');});
  GM_registerMenuCommand('Restaurar peças Neo e tabuleiro Light',()=>{GM_setValue(KEY,defaults());apply();});
  async function refreshTheme(){
    apply();
    const t=getTheme();
    const urls=[...new Set([t.board||FALLBACK_BOARD,...Object.values(t.pieces)])].filter(u=>valid(u)&&!u.startsWith('data:')&&!imgCache.has(u));
    await Promise.all(urls.map(async u=>{const result=await portable(u);if(result&&result.startsWith('data:'))imgCache.set(u,result);}));
    apply();
  }
  if(isLichess){
    setStatus('Chess.com Theme 1.6 · '+(getTheme().board===LIGHT_BOARD?'Light':getTheme().board?'tabuleiro salvo':'Light'));
    let scheduled=false;
    new MutationObserver(records=>{
      if(scheduled)return;
      if(!records.some(r=>[...r.addedNodes].some(n=>n.nodeType===1&&(n.matches?.('cg-board')||n.querySelector?.('cg-board')))||[...r.removedNodes].includes(style)))return;
      scheduled=true;
      requestAnimationFrame(()=>{scheduled=false;if(!style?.isConnected)apply();else enforceLightBoard();});
    }).observe(document.documentElement,{childList:true,subtree:true});
    refreshTheme().catch(e=>{console.error('[Chess.com Theme]',e);setStatus('Tema: erro ao carregar imagens');});
    GM_registerMenuCommand('Ativar/desativar indicadores Chess.com',()=>{const next=!markersEnabled();GM_setValue(MARKERS_KEY,next);apply();alert('Indicadores Chess.com: '+(next?'ativados':'desativados'));});
    GM_registerMenuCommand('Reaplicar tema salvo',()=>refreshTheme().then(()=>setStatus('Tema reaplicado')));
    GM_registerMenuCommand('Diagnóstico do tema',()=>{const b=document.querySelector('cg-board');alert('Versão: 1.6 | Tabuleiros: '+document.querySelectorAll('cg-board').length+' | Light: '+(getTheme().board===LIGHT_BOARD?'sim':'não')+' | CSS: '+(b?getComputedStyle(b).backgroundImage.slice(0,200):'sem tabuleiro')+' | Pseudo: '+(b?getComputedStyle(b,'::before').backgroundImage.slice(0,100):'-'));});
    if(typeof GM_addValueChangeListener==='function')GM_addValueChangeListener(KEY,()=>refreshTheme());
  }
})();
