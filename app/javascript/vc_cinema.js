// DigitalSlate Cinematic 3D Visiting Card Hero Timeline
// Coordinates the 4-act visual story (connect -> scan -> build -> present),
// pauses when off-screen, supports desktop pointer parallax & manual replay,
// and honors prefers-reduced-motion with a clean static composition.

function initVisitingCardCinema() {
  const roots = document.querySelectorAll("[data-vc-cinema]");
  if (!roots.length) return;

  const prefersReducedMotion = window.matchMedia &&
    window.matchMedia("(prefers-reduced-motion: reduce)").matches;

  const STEPS = [
    { key: "connect", duration: 2200 },
    { key: "scan", duration: 2800 },
    { key: "build", duration: 2800 },
    { key: "present", duration: 4200 }
  ];

  roots.forEach(function (root) {
    if (root.dataset.vccBound) return;
    root.dataset.vccBound = "true";

    const buttons = root.querySelectorAll("[data-vcc-go]");
    const replayBtn = root.querySelector("[data-vcc-replay]");
    const tiltStage = root.querySelector("[data-vcc-tilt]");
    let currentIdx = 0;
    let timerId = null;
    let inView = true;

    function updateActiveButtons(stageKey) {
      buttons.forEach(function (btn) {
        const active = btn.getAttribute("data-vcc-go") === stageKey;
        btn.classList.toggle("is-active", active);
        btn.setAttribute("aria-pressed", active ? "true" : "false");
      });
    }

    function applyStage(idx) {
      currentIdx = idx % STEPS.length;
      const key = STEPS[currentIdx].key;
      root.setAttribute("data-stage", key);
      updateActiveButtons(key);
    }

    function clearTimer() {
      if (timerId) {
        window.clearTimeout(timerId);
        timerId = null;
      }
    }

    function scheduleNext() {
      clearTimer();
      if (prefersReducedMotion || !inView) return;
      const wait = STEPS[currentIdx].duration;
      timerId = window.setTimeout(function () {
        applyStage(currentIdx + 1);
        scheduleNext();
      }, wait);
    }

    function jumpTo(stageKey) {
      const idx = STEPS.findIndex(function (s) { return s.key === stageKey; });
      if (idx === -1) return;
      // Brief reflow reset when jumping back to the same animated stage (e.g., scan/build)
      if (currentIdx === idx) {
        root.setAttribute("data-stage", "reset");
        void root.offsetWidth;
      }
      applyStage(idx);
      scheduleNext();
    }

    buttons.forEach(function (btn) {
      btn.addEventListener("click", function () {
        jumpTo(btn.getAttribute("data-vcc-go"));
      });
    });

    if (replayBtn) {
      replayBtn.addEventListener("click", function () {
        clearTimer();
        root.setAttribute("data-stage", "reset");
        void root.offsetWidth;
        applyStage(0);
        scheduleNext();
      });
    }

    // Subtle desktop-only pointer parallax
    if (tiltStage && !prefersReducedMotion) {
      root.addEventListener("pointermove", function (e) {
        if (e.pointerType === "touch") return;
        const rect = tiltStage.getBoundingClientRect();
        if (!rect.width || !rect.height) return;
        const px = (e.clientX - rect.left) / rect.width - 0.5;
        const py = (e.clientY - rect.top) / rect.height - 0.5;
        tiltStage.style.setProperty("--vcc-ry", (-4 + px * 12).toFixed(2) + "deg");
        tiltStage.style.setProperty("--vcc-rx", (5 - py * 10).toFixed(2) + "deg");
      });

      root.addEventListener("pointerleave", function () {
        tiltStage.style.setProperty("--vcc-ry", "-4deg");
        tiltStage.style.setProperty("--vcc-rx", "5deg");
      });
    }

    // Reduced-motion users immediately see the complete static presentation
    if (prefersReducedMotion) {
      applyStage(3);
      return;
    }

    // Start on Act 1 and pause automatically when scrolled out of view
    applyStage(0);
    if ("IntersectionObserver" in window) {
      const obs = new IntersectionObserver(function (entries) {
        entries.forEach(function (entry) {
          inView = entry.isIntersecting;
          if (inView) {
            scheduleNext();
          } else {
            clearTimer();
          }
        });
      }, { threshold: 0.15 });
      obs.observe(root);
    } else {
      scheduleNext();
    }

    // Clean up timer before Turbo caches/navigates away
    document.addEventListener("turbo:before-cache", function onBeforeCache() {
      clearTimer();
      document.removeEventListener("turbo:before-cache", onBeforeCache);
    });
  });
}

document.addEventListener("DOMContentLoaded", initVisitingCardCinema);
document.addEventListener("turbo:load", initVisitingCardCinema);
