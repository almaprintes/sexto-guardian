/* Independent from Godot's download/initialization and from save storage. */
(() => {
  const view = document.getElementById('guardian-intro');
  const short = window.matchMedia('(prefers-reduced-motion: reduce)').matches;
  const introMs = short ? 750 : 2850;
  const minLoadingMs = short ? 350 : 600;
  const start = performance.now();
  let ended = false;
  function endIntro() {
    if (ended) return;
    ended = true;
    view.classList.add('finished');
    setTimeout(() => view.remove(), short ? 0 : 350);
  }
  setTimeout(endIntro, introMs);
  // A fast cached launch still shows the Aetheria loading screen briefly.
  // A slow launch keeps the actual Godot progress bar until initialization completes.
  window.guardianFinishLoading = (removeStatus) => {
    const wait = Math.max(0, start + introMs + minLoadingMs - performance.now());
    setTimeout(() => { endIntro(); removeStatus(); }, wait);
  };
  window.guardianEndIntro = endIntro; // let a real load error be seen immediately
})();
