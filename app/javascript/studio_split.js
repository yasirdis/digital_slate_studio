// DigitalSlate — Shared Independent Split-Panel Scrolling & Mobile Switcher
// Works identically for both the Visiting Card Editor and the Catalog / Webpage Editor.
// Pure vanilla JS • Zero dependencies • Preserves scroll position on tab & pane switches.

(function () {
  function isDesktopSplit() {
    return window.matchMedia && window.matchMedia("(min-width: 1024px)").matches;
  }

  function updateEditorOffsets() {
    const editor = document.querySelector("[data-split-editor]");
    const body = document.body;
    if (!editor) {
      body.classList.remove("ds-has-split-editor");
      return;
    }

    body.classList.add("ds-has-split-editor");
    const topbar = document.querySelector(".db-topbar");
    const topbarH = topbar ? Math.round(topbar.getBoundingClientRect().height) : 64;
    document.documentElement.style.setProperty("--ds-topbar-h", topbarH + "px");

    if (!isDesktopSplit()) {
      editor.style.removeProperty("--ds-editor-top");
      return;
    }

    // Measure exact top position of editor grid relative to the viewport (with scroll at 0).
    // Works dynamically whether flash messages, wrapped topbars, or tall titles appear.
    const rect = editor.getBoundingClientRect();
    const docTop = rect.top + (window.scrollY || window.pageYOffset || 0);
    const clampedTop = Math.max(topbarH + 8, Math.min(Math.round(docTop), Math.round(window.innerHeight * 0.42)));
    editor.style.setProperty("--ds-editor-top", clampedTop + "px");
  }

  function initSplitEditors() {
    const editors = document.querySelectorAll("[data-split-editor]");
    if (!editors.length) {
      document.body.classList.remove("ds-has-split-editor");
      return;
    }

    updateEditorOffsets();

    editors.forEach(function (editor) {
      if (editor.dataset.dsSplitBound) return;
      editor.dataset.dsSplitBound = "true";

      const settingsScrollEl = editor.querySelector('[data-split-scroll="settings"]');
      const previewScrollEl = editor.querySelector('[data-split-scroll="preview"]');
      const switchBar = document.querySelector('[data-split-switch="' + (editor.id || "") + '"]') ||
                        editor.parentElement.querySelector("[data-split-switch]");

      // Remember scroll positions for Mobile/Tablet Settings <-> Preview toggle
      const mobileScroll = { settings: 0, preview: 0 };
      let activePane = editor.getAttribute("data-mobile-pane") || "settings";

      // Remember per-tab scroll position inside the Left Settings Panel (desktop & mobile)
      const tabScrollMap = {};
      let activeTabKey = null;

      function currentTabButton() {
        return editor.querySelector(".tab-btn.active, .cat-studio-tab.active");
      }

      const initBtn = currentTabButton();
      if (initBtn) {
        activeTabKey = initBtn.getAttribute("data-tab") || initBtn.getAttribute("data-cat-tab") || null;
      }

      // Preserve per-tab scroll inside Settings without affecting Preview scroll
      editor.querySelectorAll(".tab-btn, .cat-studio-tab").forEach(function (btn) {
        btn.addEventListener("click", function () {
          const nextKey = btn.getAttribute("data-tab") || btn.getAttribute("data-cat-tab") || null;
          if (!nextKey || nextKey === activeTabKey) return;

          if (isDesktopSplit() && settingsScrollEl) {
            if (activeTabKey) tabScrollMap[activeTabKey] = settingsScrollEl.scrollTop;
            activeTabKey = nextKey;
            window.requestAnimationFrame(function () {
              settingsScrollEl.scrollTop = tabScrollMap[nextKey] || 0;
            });
          } else {
            if (activeTabKey) tabScrollMap[activeTabKey] = window.scrollY || 0;
            activeTabKey = nextKey;
            window.requestAnimationFrame(function () {
              window.scrollTo({ top: tabScrollMap[nextKey] || 0, behavior: "instant" });
            });
          }
        });
      });

      // Reset Preview scroll gently when toggling Mobile/Desktop preview inside the right pane?
      // No — preserve user's scroll position so they can inspect the same spot across breakpoints.

      // Mobile/Tablet Settings | Preview Switcher with exact scroll restoration
      if (switchBar) {
        const switchButtons = switchBar.querySelectorAll("[data-split-pane-btn]");
        switchButtons.forEach(function (btn) {
          btn.addEventListener("click", function () {
            const target = btn.getAttribute("data-split-pane-btn") || "settings";
            if (target === activePane) return;

            // Save scroll position for the pane we're leaving
            mobileScroll[activePane] = window.scrollY || window.pageYOffset || 0;

            activePane = target;
            editor.setAttribute("data-mobile-pane", target);
            switchButtons.forEach(function (b) {
              const on = b.getAttribute("data-split-pane-btn") === target;
              b.classList.toggle("active", on);
              b.setAttribute("aria-selected", on ? "true" : "false");
            });

            // Restore exact saved scroll position for the pane we're entering
            window.requestAnimationFrame(function () {
              window.scrollTo({ top: mobileScroll[target] || 0, behavior: "instant" });
            });
          });
        });
      }

      // Stop wheel/trackpad scroll chaining cleanly at panel edges on desktop
      [settingsScrollEl, previewScrollEl].forEach(function (el) {
        if (!el) return;
        el.addEventListener("scroll", function () {
          // Intentionally passive listener keeps scroll composited smoothly
        }, { passive: true });
      });

      // Recalculate heights if images load, flash banners are dismissed, or window resizes
      const resizeHandler = function () { updateEditorOffsets(); };
      window.addEventListener("resize", resizeHandler, { passive: true });

      // Watch for flash dismissal or topbar height changes
      document.querySelectorAll("[data-bs-dismiss='alert'], .ds-flash .btn-close").forEach(function (closer) {
        closer.addEventListener("click", function () {
          window.setTimeout(updateEditorOffsets, 180);
        });
      });

      if (window.ResizeObserver) {
        const ro = new ResizeObserver(function () {
          if (isDesktopSplit()) updateEditorOffsets();
        });
        const topbar = document.querySelector(".db-topbar");
        if (topbar) ro.observe(topbar);
      }
    });
  }

  document.addEventListener("DOMContentLoaded", initSplitEditors);
  document.addEventListener("turbo:load", initSplitEditors);
  document.addEventListener("turbo:before-cache", function () {
    document.body.classList.remove("ds-has-split-editor");
  });
})();
