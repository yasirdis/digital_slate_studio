// DigitalSlate Landing & Product Pages — Lightweight Scroll Reveal, 3D Tilt & Mockup Switcher
// Zero WebGL/Three.js, zero inline handlers, respects prefers-reduced-motion.

function initLandingMotion() {
  const prefersReducedMotion = window.matchMedia && window.matchMedia("(prefers-reduced-motion: reduce)").matches;

  // Scroll-based reveals using IntersectionObserver
  const reveals = document.querySelectorAll(".lp-reveal");
  if (reveals.length > 0) {
    if (prefersReducedMotion || !("IntersectionObserver" in window)) {
      reveals.forEach(function (el) { el.classList.add("is-in"); });
    } else {
      const observer = new IntersectionObserver(function (entries) {
        entries.forEach(function (entry) {
          if (entry.isIntersecting) {
            entry.target.classList.add("is-in");
            observer.unobserve(entry.target);
          }
        });
      }, { threshold: 0.12, rootMargin: "0px 0px -40px 0px" });

      reveals.forEach(function (el) {
        if (!el.dataset.lpObserved) {
          el.dataset.lpObserved = "true";
          observer.observe(el);
        }
      });
    }
  }

  // Subtle interactive 3D pointer parallax on hero showcase cluster
  const hero = document.querySelector(".lp-hero");
  const cluster = document.querySelector(".lp-3d-cluster");
  if (hero && cluster && !prefersReducedMotion && !hero.dataset.lpParallaxBound) {
    hero.dataset.lpParallaxBound = "true";
    hero.addEventListener("pointermove", function (e) {
      if (e.pointerType === "touch") return;
      const rect = hero.getBoundingClientRect();
      if (!rect.width || !rect.height) return;
      const px = (e.clientX - rect.left) / rect.width - 0.5;
      const py = (e.clientY - rect.top) / rect.height - 0.5;
      cluster.style.setProperty("--lp-ry", (-12 + px * 16).toFixed(2) + "deg");
      cluster.style.setProperty("--lp-rx", (8 - py * 12).toFixed(2) + "deg");
    });

    hero.addEventListener("pointerleave", function () {
      cluster.style.setProperty("--lp-ry", "-12deg");
      cluster.style.setProperty("--lp-rx", "8deg");
    });
  }

  // Lightweight 3D tilt parallax on product showcase cards & hero illustrations
  if (!prefersReducedMotion) {
    document.querySelectorAll(".pd-3d-tilt").forEach(function (stage) {
      if (stage.dataset.pdTiltBound) return;
      stage.dataset.pdTiltBound = "true";
      const rig = stage.querySelector(".pd-illus-rig");
      if (!rig) return;

      stage.addEventListener("pointermove", function (e) {
        if (e.pointerType === "touch") return;
        const rect = stage.getBoundingClientRect();
        if (!rect.width || !rect.height) return;
        const px = (e.clientX - rect.left) / rect.width - 0.5;
        const py = (e.clientY - rect.top) / rect.height - 0.5;
        stage.style.setProperty("--pd-ry", (-10 + px * 18).toFixed(2) + "deg");
        stage.style.setProperty("--pd-rx", (8 - py * 14).toFixed(2) + "deg");
      });

      stage.addEventListener("pointerleave", function () {
        stage.style.setProperty("--pd-ry", "-10deg");
        stage.style.setProperty("--pd-rx", "8deg");
      });
    });
  }

  // Interactive mockup tab/filter switching on dedicated product pages
  document.querySelectorAll("[data-mockup-root]").forEach(function (root) {
    if (root.dataset.pdMockupBound) return;
    root.dataset.pdMockupBound = "true";

    const tabs = root.querySelectorAll("[data-mockup-tab]");
    const panels = root.querySelectorAll("[data-mockup-panel]");
    const items = root.querySelectorAll("[data-mockup-item]");

    tabs.forEach(function (tab) {
      tab.addEventListener("click", function () {
        const key = tab.getAttribute("data-mockup-tab");
        tabs.forEach(function (t) {
          const active = t === tab;
          t.classList.toggle("active", active);
          t.setAttribute("aria-selected", active ? "true" : "false");
        });

        if (panels.length > 0) {
          panels.forEach(function (panel) {
            panel.classList.toggle("active", panel.getAttribute("data-mockup-panel") === key);
          });
        }

        if (items.length > 0) {
          items.forEach(function (item) {
            const match = key === "all" || item.getAttribute("data-mockup-item") === key;
            item.classList.toggle("is-hidden", !match);
          });
        }
      });
    });
  });

  // Focus enquiry form input smoothly when CTA button specifies data-focus-target
  document.querySelectorAll("[data-focus-target]").forEach(function (trigger) {
    if (trigger.dataset.pdFocusBound) return;
    trigger.dataset.pdFocusBound = "true";
    trigger.addEventListener("click", function () {
      const targetId = trigger.getAttribute("data-focus-target");
      if (!targetId) return;
      setTimeout(function () {
        const field = document.getElementById(targetId);
        if (field && typeof field.focus === "function") {
          field.focus({ preventScroll: true });
        }
      }, 300);
    });
  });
}

document.addEventListener("DOMContentLoaded", initLandingMotion);
document.addEventListener("turbo:load", initLandingMotion);
