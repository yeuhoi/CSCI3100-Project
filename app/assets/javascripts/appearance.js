(() => {
  const root = document.documentElement;
  const system = window.matchMedia("(prefers-color-scheme: dark)");
  const key = "cufind-appearance";
  let saved;
  try { saved = localStorage.getItem(key); } catch { /* Storage can be disabled. */ }
  if (saved === "day" || saved === "night") root.dataset.theme = saved;

  document.addEventListener("DOMContentLoaded", () => {
    const toggle = document.querySelector(".theme-toggle");
    function refresh() {
      const night = root.dataset.theme ? root.dataset.theme === "night" : system.matches;
      toggle.setAttribute("aria-checked", String(night));
      toggle.title = night ? "Switch to day mode" : "Switch to night mode";
      toggle.textContent = night ? "☀" : "☾";
      toggle.hidden = false;
    }
    toggle.addEventListener("click", () => {
      root.dataset.theme = toggle.getAttribute("aria-checked") === "true" ? "day" : "night";
      try { localStorage.setItem(key, root.dataset.theme); } catch { /* Keep the choice for this page. */ }
      refresh();
    });
    if (system.addEventListener) system.addEventListener("change", refresh);
    else system.addListener(refresh);
    refresh();
  });
})();
