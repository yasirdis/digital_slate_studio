// DigitalSlate Landing Page — Lightweight Scroll Reveal & 3D Hero Parallax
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
}

document.addEventListener("DOMContentLoaded", initLandingMotion);
document.addEventListener("turbo:load", initLandingMotion);
