// Physical key states for embedded players. The page never receives typed text.
(() => {
    const canvas = document.getElementById('canvas');
    canvas.tabIndex = 0;
    const active = new Set();
    const directions = {KeyW:1,ArrowUp:1,KeyA:2,ArrowLeft:2,KeyS:4,ArrowDown:4,KeyD:8,ArrowRight:8};
    const fallback = {w:'KeyW',a:'KeyA',s:'KeyS',d:'KeyD',
        arrowup:'ArrowUp',arrowdown:'ArrowDown',arrowleft:'ArrowLeft',arrowright:'ArrowRight'};
    const state = window.InkboundKeys = {mask:0};
    function clear() {
        state.mask=0;
        active.clear();
    }
    function focus() {
        if (document.activeElement!==canvas) canvas.focus({preventScroll:true});
    }
    function key(e) {
        const code=directions[e.code] ? e.code : fallback[String(e.key).toLowerCase()];
        const press=e.type==='keydown';
        if (press && (e.metaKey || e.ctrlKey || e.altKey)) return;
        if (press && e.target!==canvas && e.target!==document.body && e.target!==window) return;
        if (code) {
            if (press) {
                focus();
                active.add(code);
            } else {
                active.delete(code);
            }
            state.mask=0;
            for (const k of active) state.mask |= directions[k];
        }
        if (code || e.code==='Space' || e.code==='Tab') e.preventDefault();
    }
    canvas.addEventListener('pointerdown',focus,true);
    canvas.addEventListener('click',focus,true);
    window.addEventListener('keydown',key,true);
    window.addEventListener('keyup',key,true);
    window.addEventListener('blur',clear);
    window.addEventListener('pagehide',clear);
    document.addEventListener('visibilitychange',()=>{ if (document.hidden) clear(); });
    window.addEventListener('load',()=>{ if (document.activeElement===document.body) focus(); },{once:true});
})();
