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
  const markerColors = {'#15781b':'#ff9e18','#882020':'#eb3434','#003088':'#3b83d5','#e68f00':'#f5cc32'};
  const MARKER_STYLE_KEY='myChessTheme_markerStyle_v2';
  const markerStyle=()=>({last:'rgba(109,149,173,.25)',selected:'rgba(95,145,177,.58)',dot:'rgba(0,0,0,.23)',capture:'rgba(0,0,0,.28)',...(GM_getValue(MARKER_STYLE_KEY,null)||{})});
  function copyMarkerColors(){
    const board=findBoard();
    if(!board){alert('Abra um tabuleiro no Chess.com e tente novamente.');return;}
    const nodes=deepElements(board,'.highlight,.hint,.capture-hint');
    if(board.shadowRoot)nodes.push(...deepElements(board.shadowRoot,'.highlight,.hint,.capture-hint'));
    const visible=[...new Set(nodes)].filter(el=>el.getBoundingClientRect().width>0&&el.getBoundingClientRect().height>0&&getComputedStyle(el).visibility!=='hidden');
    function colorOf(el){
      const st=getComputedStyle(el);
      for(const p of [null,'::before','::after']){
        const css=p?getComputedStyle(el,p):st;
        const m=/^rgba?\(\s*(\d+(?:\.\d+)?)[, ]+\s*(\d+(?:\.\d+)?)[, ]+\s*(\d+(?:\.\d+)?)(?:\s*[,/]\s*([\d.]+))?\s*\)$/.exec(css.backgroundColor);
        if(!m)continue;
        const alpha=Number(m[4]??1)*Number(st.opacity||1)*(p?Number(css.opacity||1):1);
        if(alpha>0)return 'rgba('+m[1]+','+m[2]+','+m[3]+','+Math.min(1,alpha)+')';
      }
      return null;
    }
    const highlights=visible.filter(e=>e.classList.contains('highlight')).map(colorOf).filter(Boolean);
    if(!highlights.length){alert('Não encontrei destaques de lance. Faça um lance no Chess.com, desmarque a peça e tente novamente.');return;}
    const last=highlights.sort((a,b)=>highlights.filter(x=>x===b).length-highlights.filter(x=>x===a).length)[0];
    const dot=visible.filter(e=>e.classList.contains('hint')&&!e.classList.contains('capture-hint')).map(colorOf).find(Boolean);
    const cap=visible.filter(e=>e.classList.contains('capture-hint')).map(colorOf).find(Boolean);
    GM_setValue(MARKER_STYLE_KEY,{...markerStyle(),last,selected:last,...(dot?{dot}:{}),...(cap?{capture:cap}:{})});
    alert('Cor do último lance importada'+(dot?' e pontos importados':'')+'. Recarregue o Lichess.');
  }
  function markerRules() {
    const board = 'html body .cg-wrap cg-board';
    const c=markerStyle();
    const clickColor='rgba(95,145,177,.58)';
    const captureColor='rgba(0,0,0,.30)';
    const rules = [
      `${board} square.last-move {background:${c.last} !important;box-shadow:none !important;}`, `${board} square.selected {background:${clickColor} !important;box-shadow:inset 0 0 0 2px rgba(90,140,170,.4) !important;border-radius:0!important;}`,
      `${board} square.check {background:radial-gradient(circle closest-side,rgba(255,0,0,.8),rgba(255,0,0,.45) 55%,transparent 100%) !important;box-shadow:none !important;}`,
      `${board} square.move-dest,${board} square.premove-dest {background-image:radial-gradient(circle closest-side,${c.dot} 0 25%,transparent 26%) !important;background-color:transparent!important;box-shadow:none !important;border:0 !important;border-radius:0!important;}`,
      `${board} square.move-dest.oc,${board} square.premove-dest.oc {background-image:radial-gradient(circle closest-side,transparent 0 76%,${captureColor} 77% 99%,transparent 100%) !important;background-color:transparent!important;box-shadow:none !important;border:0 !important;border-radius:0!important;}`,
      `${board} square.move-dest::before,${board} square.move-dest::after,${board} square.premove-dest::before,${board} square.premove-dest::after,${board} square.selected::before,${board} square.selected::after {content:none !important;display:none !important;}`,
      `${board} square.move-dest:hover {background-color:rgba(0,0,0,.08) !important;}`,
      `${board} square.current-premove {background:rgba(230,32,32,.45) !important;}`,
      `${board} square.last-move.move-dest {background-color:${c.last} !important;}`, `${board} square.selected.move-dest {background-color:${clickColor} !important;}`,
      `${board} square.selected.check {background:radial-gradient(circle closest-side,rgba(255,0,0,.8),transparent 100%) !important;}`,
      'html body .cg-wrap .cg-shapes {opacity:1 !important;}',
      'html body .cg-wrap .cg-shapes circle[data-cct-replaced],html body .cg-wrap .cg-shapes line[data-cct-replaced],html body .cg-wrap .cg-shapes-below circle[data-cct-replaced],html body .cg-wrap .cg-shapes-below line[data-cct-replaced]{visibility:hidden !important;}',
      'html body .cg-wrap .cg-shapes [data-cct-shape],html body .cg-wrap .cg-shapes-below [data-cct-shape]{pointer-events:none !important;}'
    ];
    // The underlying glyph and puzzle status remain authoritative.
    for(const root of ['.cg-custom-svgs','.cg-custom-below']) {
      const sel='html body .cg-wrap '+root;
      const grades={'#22ac38':'#81b64c','#df5353':'#ca3431','#56b4e9':'#e4b540','#e69f00':'#e58a35','#168226':'#26a7a2','#ea45d8':'#5c8bb0','#82c2ef':'#9b9b98'};
      for(const [oldColor,newColor] of Object.entries(grades)){
        rules.push(sel+' circle[fill="'+oldColor+'" i]{fill:'+newColor+' !important;filter:none !important;stroke:none !important;}');
      }
      rules.push(sel+' g:has(>circle[fill="#22ac38" i])>path,'+sel+' g:has(>circle[fill="#df5353" i])>path{fill:#fff !important;}');
    }
    rules.push(
      'html body .cg-wrap cg-board square.move-dest.oc,html body .cg-wrap cg-board square.premove-dest.oc{border-radius:0!important;outline:none!important;}',
      'html body .cg-wrap .cg-shapes rect[data-cct-hint],html body .cg-wrap .cg-shapes-below rect[data-cct-hint]{fill:#81b64c!important;stroke:#81b64c!important;}',
      'html body .puzzle__feedback.good .icon,html body .puzzle__feedback.fail .icon{flex:0 0 48px!important;width:48px!important;height:48px!important;line-height:48px!important;font:bold 34px/48px Arial,sans-serif!important;border-radius:50%!important;text-align:center;color:#fff!important;}',
      'html body .puzzle__feedback.good .icon{background:#81b64c!important;}',
      'html body .puzzle__feedback.fail .icon{background:#ca3431!important;}',
      'html body .puzzle__feedback.good .instruction strong{color:#54832c!important;}',
      'html body .puzzle__feedback.fail .instruction strong{color:#ca3431!important;}',
      'html body .puzzle__moves move.good glyph,html body .puzzle__moves move.win glyph,html body .puzzle__moves move.fail glyph,html body .puzzle__moves move.retry glyph{display:inline-flex!important;align-items:center;justify-content:center;min-width:19px;height:19px;padding:0 3px;border-radius:50%;font:bold 13px/1 Arial,sans-serif!important;color:#fff!important;box-sizing:border-box;}',
      'html body .puzzle__moves move.good glyph,html body .puzzle__moves move.win glyph{background:#81b64c!important;}',
      'html body .puzzle__moves move.fail glyph{background:#ca3431!important;}',
      'html body .puzzle__moves move.retry glyph{background:#e4b540!important;}',
      'html body .puzzle__session .result-win,html body .puzzle__session .result-good{background:#81b64c!important;color:#fff!important;}',
      'html body .puzzle__session .result-fail{background:#ca3431!important;color:#fff!important;}',
      'html body .puzzle__feedback.after .continue{background:#81b64c!important;color:white!important;border-radius:7px!important;font-weight:700!important;box-shadow:0 3px 0 #547c2f!important;min-height:45px;}',
      'html body .puzzle__feedback.after .continue:hover{background:#95c65c!important;}'
    );
    return rules;
  }
  // Repaint Chessground's existing drawing elements, without generating moves or changing game state.
  function repaintDrawings() {
    const enabled=markersEnabled();
    const ns='http://www.w3.org/2000/svg';
    const hintActive=Array.from(document.querySelectorAll('main.puzzle .puzzle__feedback .view_solution')).some(group=>{
      const buttons=group.querySelectorAll('button');
      return buttons.length>=2 && buttons[0].classList.contains('button') && !buttons[0].classList.contains('button-empty');
    });
    for(const root of document.querySelectorAll('.cg-wrap .cg-shapes,.cg-wrap .cg-shapes-below')){
      // Native hint is the last green circle in the puzzle drawing layer.
      // Unlike manual drawings it is appended by Lichess after its user shapes.
      const inPuzzle=!!root.closest('main.puzzle');
      const greens=Array.from(root.querySelectorAll('circle[stroke][cx][cy]')).filter(el=>(el.getAttribute('stroke')||'').toLowerCase()==='#15781b'&&!el.closest('defs'));
      const hintCircle=hintActive&&inPuzzle?greens[greens.length-1]:null;
      for(const shape of root.querySelectorAll('[data-cct-shape]')){
        if(!enabled || !shape.previousElementSibling?.hasAttribute('data-cct-replaced'))shape.remove();
      }
      for(const el of root.querySelectorAll('circle[stroke][cx][cy],line[stroke][marker-end]')){
        const color=(el.getAttribute('stroke')||'').toLowerCase();
        if(!enabled){el.removeAttribute('data-cct-replaced');continue;}
        if(!markerColors[color] || el.closest('defs') || el.getAttribute('fill') && el.tagName.toLowerCase()==='circle' && el.getAttribute('fill')!=='none')continue;
        const circle=el.tagName.toLowerCase()==='circle';
        const attrs=circle?['cx','cy','r','opacity','stroke']:['x1','y1','x2','y2','opacity','stroke','stroke-width'];
        const isHint=circle && el===hintCircle;
        const signature=attrs.map(k=>el.getAttribute(k)).join('|')+'|'+isHint;
        const old=el.nextElementSibling;
        if(old?.hasAttribute('data-cct-shape') && old.getAttribute('data-cct-signature')===signature)continue;
        if(old?.hasAttribute('data-cct-shape'))old.remove();
        const num=k=>Number(el.getAttribute(k));
        const originalOpacity=el.hasAttribute('opacity')?num('opacity'):1;
        let replacement;
        if(circle){
          const cx=num('cx'),cy=num('cy'),r=num('r');
          if(!Number.isFinite(cx+cy+r)||r<=0)continue;
          // Chessground uses one unit per square (or pixel units in older builds).
          const size=r<1?1:Math.max(1,2*r+num('stroke-width'));
          replacement=document.createElementNS(ns,'rect');
          const inset=isHint?size*.035:0;
          for(const [k,v] of Object.entries({x:cx-size/2+inset,y:cy-size/2+inset,width:size-2*inset,height:size-2*inset,fill:isHint?'#81b64c':color==='#15781b'?'#e62020':markerColors[color],opacity:isHint?.55:.55*originalOpacity}))replacement.setAttribute(k,v);
          if(isHint){
            replacement.setAttribute('data-cct-hint','');
            replacement.setAttribute('stroke','#81b64c');
            replacement.setAttribute('stroke-width',size*.065);
          }
        } else {
          const x1=num('x1'),y1=num('y1'),x2=num('x2'),y2=num('y2'),dx=x2-x1,dy=y2-y1,len=Math.hypot(dx,dy);
          if(!Number.isFinite(len)||len<.001)continue;
          const sw=num('stroke-width'),unit=sw>1?sw*6.4:1;
          const ux=dx/len,uy=dy/len,nx=-uy,ny=ux;
          const tip=[x2+ux*.15*unit,y2+uy*.15*unit],head=.35*unit,shaft=.12*unit,wide=.26*unit;
          const base=[tip[0]-ux*head,tip[1]-uy*head];
          const points=[[x1+nx*shaft,y1+ny*shaft],[base[0]+nx*shaft,base[1]+ny*shaft],[base[0]+nx*wide,base[1]+ny*wide],tip,[base[0]-nx*wide,base[1]-ny*wide],[base[0]-nx*shaft,base[1]-ny*shaft],[x1-nx*shaft,y1-ny*shaft]];
          replacement=document.createElementNS(ns,'polygon');
          replacement.setAttribute('points',points.map(p=>p.join(',')).join(' '));
          replacement.setAttribute('fill',markerColors[color]);
          replacement.setAttribute('opacity',.80*originalOpacity);
        }
        replacement.setAttribute('data-cct-shape','');
        replacement.setAttribute('data-cct-signature',signature);
        el.setAttribute('data-cct-replaced','');
        el.after(replacement);
      }
    }
  }

  const PUZZLE_LAYOUT_KEY='myChessTheme_puzzleLayout_v1';
  const FOCUS_KEY='myChessTheme_puzzleFocus_v1';
  const PUZZLE_LAYOUT_CSS = `
@media(min-width:1000px) and (min-height:480px){
body.cct-puzzle-ui {
  --cct-nav:170px;
  --cct-bg:#302e2b;
  --cct-panel:#262421;
  --cct-board:min(calc(100vh - 105px),calc((100vw - var(--cct-nav) - 72px)*.53));
  background:var(--cct-bg)!important;
  background-image:none!important;
  color:#c3c1bf;
}
body.cct-puzzle-ui #top{display:none!important}
body.cct-puzzle-ui #main-wrap{
  display:block!important;
  width:auto!important;
  max-width:none!important;
  min-height:100vh;
  margin:0 0 0 var(--cct-nav)!important;
  padding:18px 28px 32px 36px!important;
  box-sizing:border-box;
}
body.cct-puzzle-ui main.puzzle:not(.puzzle--nvui){
  width:100%!important;
  max-width:1250px!important;
  margin:0 auto!important;
  display:grid!important;
  grid-template-columns:var(--cct-board) 0px minmax(270px,1fr)!important;
  grid-template-areas:"board gauge tools" "session . controls" "kb-move . side"!important;
  grid-template-rows:var(--cct-board) minmax(48px,auto) auto!important;
  gap:0 0!important;
  align-items:start!important;
  position:relative;
}
body.cct-puzzle-ui main.puzzle.gauge-on{grid-template-columns:var(--cct-board) 14px minmax(270px,1fr)!important}
body.cct-puzzle-ui .puzzle__board{
  width:var(--cct-board)!important;height:var(--cct-board)!important;
  max-width:none!important;max-height:none!important;
  min-width:0!important;min-height:0!important;
  align-self:start!important;
}
body.cct-puzzle-ui .puzzle__board .cg-wrap{width:100%!important;height:100%!important}
body.cct-puzzle-ui .puzzle__board cg-board{border-radius:3px!important}
body.cct-puzzle-ui .puzzle__tools{
  margin-left:24px!important;
  height:var(--cct-board)!important;
  min-height:0!important;
  max-height:none!important;
  background:var(--cct-panel)!important;
  box-shadow:none!important;
  border:0!important;
  border-radius:5px 5px 0 0!important;
  display:flex!important;flex-direction:column!important;overflow:hidden;
}
body.cct-puzzle-ui .puzzle__tools::before{
  content:"Problemas";
  flex:0 0 70px;
  box-sizing:border-box;
  display:flex;align-items:center;justify-content:center;
  background:#211f1c;
  color:#eceae7;
  font:800 28px/1.1 Arial,sans-serif;
  letter-spacing:-.6px;
}
body.cct-puzzle-ui .puzzle__tools .ceval-wrap.none{display:none!important}
body.cct-puzzle-ui .puzzle__moves{display:none!important}
body.cct-puzzle-ui.cct-history .puzzle__moves{
  display:block!important;flex:1 1 140px!important;min-height:80px;max-height:38%;
  background:#211f1c!important;border-bottom:1px solid #3d3a36!important;
}
body.cct-puzzle-ui .puzzle__feedback{
  flex:1 1 auto!important;
  min-height:0!important;
  background:transparent!important;
  padding:24px!important;
  display:flex!important;flex-direction:column!important;
  justify-content:flex-start!important;
  box-sizing:border-box;
  overflow:auto;
}
body.cct-puzzle-ui .puzzle__feedback .player{gap:16px;align-items:center!important;margin:8px 0 12px}
body.cct-puzzle-ui .puzzle__feedback .no-square{flex:0 0 64px!important;margin:0!important}
body.cct-puzzle-ui .puzzle__feedback .instruction{
  background:#faf9f7;color:#302e2b!important;
  position:relative;border-radius:10px;padding:16px 18px;
  flex:1;min-width:0;box-sizing:border-box;
}
body.cct-puzzle-ui .puzzle__feedback .instruction::before{
  content:"";position:absolute;left:-10px;top:50%;
  border-width:8px 10px 8px 0;border-style:solid;
  border-color:transparent #faf9f7 transparent transparent;
  transform:translateY(-50%);
}
body.cct-puzzle-ui .puzzle__feedback .instruction strong{font:700 16px/1.3 Arial,sans-serif!important;color:#302e2b!important}
body.cct-puzzle-ui .puzzle__feedback .instruction em{font:400 13px/1.4 Arial,sans-serif!important;color:#66615d!important;margin-top:3px}
body.cct-puzzle-ui .puzzle__feedback .view_solution{
  margin-top:auto!important;
  display:flex!important;
  flex-direction:column;gap:8px;
  text-align:center;opacity:1!important;
}
body.cct-puzzle-ui .puzzle__feedback .view_solution .button{
  background:linear-gradient(#44413c,#37342f)!important;
  color:#e5e3df!important;
  border:1px solid #4b4843!important;
  box-shadow:0 3px 0 #1c1a18!important;
  border-radius:7px!important;
  font:700 15px/1.2 Arial,sans-serif!important;
  text-transform:none!important;
  min-height:46px;padding:13px 8px!important;
}
body.cct-puzzle-ui .puzzle__feedback .view_solution .button:hover{background:#514d47!important}
body.cct-puzzle-ui .puzzle__feedback .view_solution .button + .button{
  background:transparent!important;border-color:transparent!important;box-shadow:none!important;
  color:#aaa7a2!important;font-size:12px!important;min-height:28px;padding:6px!important;
}
body.cct-puzzle-ui .puzzle__controls{
  margin:0 0 0 24px!important;
  padding:6px 12px!important;
  background:#211f1c!important;
  border-radius:0 0 5px 5px!important;
  box-sizing:border-box;
  min-height:48px;
}
body.cct-puzzle-ui .puzzle__controls .fbt{color:#a6a39e!important}
body.cct-puzzle-ui .puzzle__controls .fbt:hover{color:#fff!important;background:#3b3834!important}
body.cct-puzzle-ui .puzzle__session{
  padding-top:12px!important;margin-top:0!important;
  max-width:var(--cct-board);
}
body.cct-puzzle-ui .puzzle__side{
  display:none!important;
  grid-area:side!important;
  min-width:0!important;
  max-width:none!important;
  width:auto!important;
  margin:12px 0 0 24px!important;
  grid-template-columns:1fr!important;
  grid-template-areas:"metas" "user" "theme" "config"!important;
  gap:8px!important;
  font-size:13px;
}
body.cct-puzzle-ui.cct-settings .puzzle__side{display:grid!important}
body.cct-puzzle-ui .puzzle__side>div{background:#262421!important;border-radius:5px!important;box-shadow:none!important}
body.cct-puzzle-ui #cct-puzzle-nav{
  display:flex!important;flex-direction:column;position:fixed;
  inset:0 auto 0 0;width:var(--cct-nav);background:#262421;
  z-index:30;box-sizing:border-box;padding:16px 0 10px;
  font:600 14px/1.3 Arial,sans-serif;color:#c6c4c0;
  overflow-y:auto;
}
#cct-puzzle-nav .cct-brand{display:flex;align-items:center;gap:8px;padding:0 15px 25px;color:#f0eeeb;font-size:24px;font-weight:800;letter-spacing:-1px}
#cct-puzzle-nav .cct-brand svg{width:28px;height:28px;flex-shrink:0;color:#81b64c}
#cct-puzzle-nav .cct-nav-item{
  display:flex;align-items:center;gap:12px;padding:12px 16px;
  text-align:left;color:#c6c4c0!important;text-decoration:none!important;
  border:0;background:transparent;cursor:pointer;font:inherit;width:100%;box-sizing:border-box;
}
#cct-puzzle-nav .cct-nav-item svg{width:21px;height:21px;flex-shrink:0;color:var(--nav-color,#a5a39f)}
#cct-puzzle-nav .cct-nav-item:hover,#cct-puzzle-nav .cct-nav-item[aria-pressed=true]{background:#35322e;color:white!important}
#cct-puzzle-nav .cct-nav-item.cct-active{background:#1f1d1b;color:#f4f2ee!important}
#cct-puzzle-nav .cct-nav-bottom{margin-top:auto}
}
#cct-puzzle-nav,#cct-focus-toggle{display:none}
@media(min-width:1000px) and (min-height:480px){
body.cct-puzzle-ui #cct-focus-toggle{
  display:flex!important;align-items:center;justify-content:center;
  position:fixed;top:25px;right:35px;z-index:40;
  width:32px;height:32px;padding:5px;box-sizing:border-box;
  background:#211f1c;color:#aaa7a2;border:0;border-radius:5px;cursor:pointer;
}
body.cct-puzzle-ui #cct-focus-toggle:hover{background:#403d38;color:#fff}
body.cct-puzzle-ui #cct-focus-toggle svg{width:22px;height:22px}
body.cct-puzzle-ui.cct-focus{
  --cct-nav:0px;
  --cct-board:min(calc(100vh - 88px),calc((100vw - 90px)*.63));
  background:#262421!important;
}
body.cct-puzzle-ui.cct-focus #cct-puzzle-nav{display:none!important}
body.cct-puzzle-ui.cct-focus #main-wrap{
  margin-left:0!important;
  padding:12px 40px 20px!important;
}
body.cct-puzzle-ui.cct-focus main.puzzle:not(.puzzle--nvui){max-width:1180px!important}
body.cct-puzzle-ui.cct-focus .puzzle__side{display:none!important}
body.cct-puzzle-ui.cct-focus .puzzle__moves{display:none!important}
body.cct-puzzle-ui.cct-focus .puzzle__session{visibility:hidden!important}
body.cct-puzzle-ui.cct-focus .puzzle__tools{background:#262421!important}
body.cct-puzzle-ui.cct-focus #cct-focus-toggle{background:#3b3834;color:#f1efeb}
}
`;
  function syncFocusButton(){
    const b=document.getElementById('cct-focus-toggle');
    if(!b)return;
    const on=document.body.classList.contains('cct-focus');
    b.title=on?'Sair do modo foco (Esc)':'Modo foco';
    b.setAttribute('aria-label',b.title);
    b.setAttribute('aria-pressed',String(on));
    b.innerHTML='<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="'+(on?'M3 9h6V3 M15 3v6h6 M21 15h-6v6 M9 21v-6H3':'M9 3H3v6 M15 3h6v6 M21 15v6h-6 M9 21H3v-6')+'"/></svg>';
  }
  function toggleFocus(next){
    if(!document.body.classList.contains('cct-puzzle-ui'))return;
    const on=typeof next==='boolean'?next:!document.body.classList.contains('cct-focus');
    GM_setValue(FOCUS_KEY,on);
    document.body.classList.toggle('cct-focus',on);
    syncFocusButton();
    requestAnimationFrame(()=>window.dispatchEvent(new Event('resize')));
  }
  function setupFocusButton(enabled){
    const existing=document.getElementById('cct-focus-toggle');
    if(!enabled){existing?.remove();document.body.classList.remove('cct-focus');return;}
    document.body.classList.toggle('cct-focus',GM_getValue(FOCUS_KEY,false)===true);
    if(!existing){
      const b=document.createElement('button');b.id='cct-focus-toggle';b.type='button';
      b.onclick=()=>toggleFocus();
      document.body.append(b);
    }
    syncFocusButton();
  }
  function setupPuzzleLayout(){
    const root=document.body;
    if(!root)return;
    const puzzle=document.querySelector('main.puzzle:not(.puzzle--nvui) .puzzle__board');
    const enabled=!!puzzle && GM_getValue(PUZZLE_LAYOUT_KEY,true)!==false;
    root.classList.toggle('cct-puzzle-ui',enabled);
    setupFocusButton(enabled);
    const existing=document.getElementById('cct-puzzle-nav');
    if(!enabled){existing?.remove();root.classList.remove('cct-settings','cct-history');return;}
    if(existing)return;
    const nav=document.createElement('nav');
    nav.id='cct-puzzle-nav';nav.setAttribute('aria-label','Menu Lichess');
    const icons={
      play:'M6 19h12M8 16h8l-2-5 3-3-4-5-4 4 1 4z',
      learn:'M3 7l9-4 9 4-9 4-9-4zm4 3v7l5 3 5-3v-7',
      puzzle:'M4 4h6v4a2 2 0 1 0 4 0V4h6v6h-4a2 2 0 1 0 0 4h4v6h-6v-4a2 2 0 1 0-4 0v4H4v-6h4a2 2 0 1 0 0-4H4z',
      watch:'M3 5h18v14H3z M10 9l5 3-5 3z',
      people:'M8 12a4 4 0 1 0 0-8 4 4 0 0 0 0 8zm8-1a3 3 0 1 0 0-6m-14 15v-3a6 6 0 0 1 12 0v3m2-6a5 5 0 0 1 5 5v1',
      settings:'M12 8a4 4 0 1 0 0 8 4 4 0 0 0 0-8z M10 2h4l1 3 3 1 3-1 2 4-2 2v2l2 2-2 4-3-1-3 1-1 3h-4l-1-3-3-1-3 1-2-4 2-2v-2l-2-2 2-4 3 1 3-1z',
      history:'M4 5h16M4 12h16M4 19h16',
      mail:'M3 5h18v14H3z M3 5l9 8 9-8',
      search:'M10 4a6 6 0 1 0 0 12 6 6 0 0 0 0-12z M15 15l5 5',
      account:'M12 12a4 4 0 1 0 0-8 4 4 0 0 0 0 8zm-8 9v-2a8 8 0 0 1 16 0v2z',
      board:'M4 4h16v16H4z M4 12h16 M12 4v16'
    };
    const icon=name=>'<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="'+icons[name]+'"/></svg>';
    const link=(name,label,href,color,active=false)=>{
      const a=document.createElement('a');a.className='cct-nav-item'+(active?' cct-active':'');a.href=href;a.style.setProperty('--nav-color',color);a.innerHTML=icon(name)+'<span></span>';a.lastElementChild.textContent=label;return a;
    };
    const button=(name,label,cls)=>{
      const b=document.createElement('button');b.type='button';b.className='cct-nav-item';b.innerHTML=icon(name)+'<span></span>';b.lastElementChild.textContent=label;b.setAttribute('aria-pressed',String(root.classList.contains(cls)));
      b.onclick=()=>{const on=root.classList.toggle(cls);b.setAttribute('aria-pressed',String(on));if(on&&cls==='cct-settings')requestAnimationFrame(()=>document.querySelector('.puzzle__side')?.scrollIntoView({block:'nearest'}));};return b;
    };
    const brand=document.createElement('a');brand.href='/';brand.className='cct-brand';brand.innerHTML=icon('play')+'<span>Lichess</span>';nav.append(brand);
    nav.append(link('play','Jogar','/','#d8c4a5'),link('learn','Aprender','/learn','#5da7d6'),link('puzzle','Problemas','/training','#ef913a',true),link('watch','Assistir','/tv','#b0b4bd'),link('people','Comunidade','/player','#86ad69'),button('history','Histórico','cct-history'),button('settings','Configurações','cct-settings'));
    const bottom=document.createElement('div');bottom.className='cct-nav-bottom';
    bottom.append(link('search','Pesquisar','/player','#9b9894'),link('mail','Mensagens','/inbox','#9b9894'),link('account','Minha conta','/account/preferences/game-display','#9b9894'));
    const restore=document.createElement('button');restore.className='cct-nav-item';restore.type='button';restore.innerHTML=icon('board')+'<span>Layout original</span>';restore.onclick=()=>{GM_setValue(PUZZLE_LAYOUT_KEY,false);setupPuzzleLayout();window.dispatchEvent(new Event('resize'));};bottom.append(restore);nav.append(bottom);root.append(nav);
    requestAnimationFrame(()=>window.dispatchEvent(new Event('resize')));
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
    rules.push(PUZZLE_LAYOUT_CSS);
    setupPuzzleLayout();
    if(!style||!style.isConnected){
      document.getElementById('my-chesscom-theme-css')?.remove();
      style=document.createElement('style');style.id='my-chesscom-theme-css';
      style.textContent=rules.join('\n');(document.head||document.documentElement).appendChild(style);
      if(!style.sheet){style.remove();style=GM_addStyle(rules.join('\n'));if(style)style.id='my-chesscom-theme-css';}
    } else style.textContent=rules.join('\n');
    enforceLightBoard();
    repaintDrawings();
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
  if(!isLichess) GM_registerMenuCommand('Copiar cores dos indicadores do Chess.com',copyMarkerColors);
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
    setStatus('Chess.com Theme 2.2 · '+(getTheme().board===LIGHT_BOARD?'Light':getTheme().board?'tabuleiro salvo':'Light'));
    GM_registerMenuCommand('Alternar layout Chess.com dos problemas',()=>{GM_setValue(PUZZLE_LAYOUT_KEY,GM_getValue(PUZZLE_LAYOUT_KEY,true)===false);setupPuzzleLayout();window.dispatchEvent(new Event('resize'));});
    GM_registerMenuCommand('Ativar/desativar modo foco',()=>toggleFocus());
    document.addEventListener('keydown',e=>{
      if(e.key==='Escape'&&!e.defaultPrevented&&document.body.classList.contains('cct-focus')&&!document.querySelector('dialog[open],.promotion-choice,#promotion-choice'))toggleFocus(false);
    });
    let scheduled=false;
    new MutationObserver(records=>{
      if(scheduled)return;
      if(!records.some(r=>[...r.addedNodes].some(n=>n.nodeType===1&&(n.matches?.('cg-board')||n.querySelector?.('cg-board')))||[...r.removedNodes].includes(style)))return;
      scheduled=true;
      requestAnimationFrame(()=>{scheduled=false;if(!style?.isConnected)apply();else {enforceLightBoard();setupPuzzleLayout();}});
    }).observe(document.documentElement,{childList:true,subtree:true});
    let drawingFrame=0;
    new MutationObserver(records=>{
      if(drawingFrame||!records.some(r=>r.target.closest?.('.cg-shapes,.cg-shapes-below,.puzzle__feedback, cg-board square')||[...r.addedNodes].some(n=>n.nodeType===1&&(n.matches?.('.cg-shapes,.cg-shapes-below')||n.querySelector?.('.cg-shapes,.cg-shapes-below')))))return;
      drawingFrame=requestAnimationFrame(()=>{drawingFrame=0;repaintDrawings();});
    }).observe(document.documentElement,{childList:true,subtree:true,attributes:true,attributeFilter:['stroke','opacity','cx','cy','r','x1','y1','x2','y2','class']});
    refreshTheme().catch(e=>{console.error('[Chess.com Theme]',e);setStatus('Tema: erro ao carregar imagens');});
    GM_registerMenuCommand('Ativar/desativar indicadores Chess.com',()=>{const next=!markersEnabled();GM_setValue(MARKERS_KEY,next);apply();alert('Indicadores Chess.com: '+(next?'ativados':'desativados'));});
    GM_registerMenuCommand('Reaplicar tema salvo',()=>refreshTheme().then(()=>setStatus('Tema reaplicado')));
    GM_registerMenuCommand('Diagnóstico do tema',()=>{const b=document.querySelector('cg-board');alert('Versão: 2.2 | Tabuleiros: '+document.querySelectorAll('cg-board').length+' | Light: '+(getTheme().board===LIGHT_BOARD?'sim':'não')+' | CSS: '+(b?getComputedStyle(b).backgroundImage.slice(0,200):'sem tabuleiro')+' | Pseudo: '+(b?getComputedStyle(b,'::before').backgroundImage.slice(0,100):'-'));});
    GM_registerMenuCommand('Restaurar indicadores Light',()=>{GM_setValue(MARKER_STYLE_KEY,null);apply();});
    if(typeof GM_addValueChangeListener==='function'){GM_addValueChangeListener(KEY,()=>refreshTheme());GM_addValueChangeListener(MARKER_STYLE_KEY,()=>apply());}
  }
})();
