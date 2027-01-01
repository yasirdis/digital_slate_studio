// DigitalSlate — 3D Animated Catalog Motion & Interactive Product Gallery Engine
// Pure vanilla JS • GPU-composited transforms • Touch-safe • Reduced-motion compliant

function initCatalog3DMotion() {
  const roots = document.querySelectorAll("[data-cat-root]");
  if (!roots.length) return;

  const reducedMotion = window.matchMedia && window.matchMedia("(prefers-reduced-motion: reduce)").matches;
  const isTouchOnly = window.matchMedia && window.matchMedia("(hover: none) and (pointer: coarse)").matches;

  // 1. Scroll-triggered reveal animations via IntersectionObserver
  if (!reducedMotion && "IntersectionObserver" in window) {
    roots.forEach(function (root) {
      if (root.dataset.catMotionReady) return;
      root.dataset.catMotionReady = "true";
      if (root.getAttribute("data-cat-3d") !== "true" && root.getAttribute("data-cat-motion") !== "true") return;

      root.classList.add("cat-js-ready");
      const targets = root.querySelectorAll("[data-cat-reveal]");
      if (!targets.length) return;

      const io = new IntersectionObserver(function (entries) {
        entries.forEach(function (entry) {
          if (entry.isIntersecting) {
            entry.target.classList.add("is-revealed");
            io.unobserve(entry.target);
          }
        });
      }, { threshold: 0.1, rootMargin: "0px 0px -30px 0px" });

      targets.forEach(function (el, idx) {
        el.style.setProperty("--cat-reveal-delay", Math.min((idx % 6) * 65, 320) + "ms");
        io.observe(el);
      });
    });
  } else {
    document.querySelectorAll("[data-cat-reveal]").forEach(function (el) {
      el.classList.add("is-revealed");
    });
  }

  // 2. Smooth 3D pointer tilt & specular glare (desktop / mouse only so mobile scroll stays silky)
  if (!reducedMotion && !isTouchOnly) {
    document.querySelectorAll("[data-cat-3d-tilt]").forEach(function (card) {
      if (card.dataset.catTiltBound) return;
      card.dataset.catTiltBound = "true";

      const maxAngle = Number(card.getAttribute("data-cat-tilt-max") || 7);

      card.addEventListener("pointermove", function (e) {
        if (e.pointerType === "touch") return;
        const rect = card.getBoundingClientRect();
        if (!rect.width || !rect.height) return;
        const px = (e.clientX - rect.left) / rect.width;
        const py = (e.clientY - rect.top) / rect.height;
        const ry = (px - 0.5) * (maxAngle * 2);
        const rx = (0.5 - py) * (maxAngle * 2);
        card.classList.add("is-tilting");
        card.style.setProperty("--cat-rx", rx.toFixed(2) + "deg");
        card.style.setProperty("--cat-ry", ry.toFixed(2) + "deg");
        card.style.setProperty("--cat-glare-x", (px * 100).toFixed(1) + "%");
        card.style.setProperty("--cat-glare-y", (py * 100).toFixed(1) + "%");
      });

      card.addEventListener("pointerleave", function () {
        card.classList.remove("is-tilting");
        card.style.setProperty("--cat-rx", "0deg");
        card.style.setProperty("--cat-ry", "0deg");
      });
    });
  }

  // 3. Scroll-linked parallax depth layers (throttled with requestAnimationFrame)
  const parallaxRoots = document.querySelectorAll('[data-cat-parallax-root="true"]');
  if (!reducedMotion && parallaxRoots.length > 0 && !document.body.dataset.catParallaxBound) {
    document.body.dataset.catParallaxBound = "true";
    let ticking = false;
    const updateParallax = function () {
      ticking = false;
      const y = window.scrollY || window.pageYOffset || 0;
      parallaxRoots.forEach(function (el) {
        el.style.setProperty("--cat-scroll", String(Math.round(y)));
      });
    };
    window.addEventListener("scroll", function () {
      if (!ticking) {
        ticking = true;
        window.requestAnimationFrame(updateParallax);
      }
    }, { passive: true });
    updateParallax();
  }

  // 4. Interactive Featured Product Gallery (thumbnails, prev/next arrows, touch swipe, keyboard)
  document.querySelectorAll("[data-cat-ig-gallery]").forEach(function (gallery) {
    if (gallery.dataset.catIgBound) return;
    gallery.dataset.catIgBound = "true";

    const mainImg = gallery.querySelector("[data-ig-main]");
    const thumbs = Array.from(gallery.querySelectorAll("[data-ig-thumb]"));
    const prevBtn = gallery.querySelector("[data-ig-prev]");
    const nextBtn = gallery.querySelector("[data-ig-next]");
    if (!mainImg || thumbs.length < 2) return;

    let currentIdx = 0;

    function goTo(idx) {
      const nextIdx = (idx + thumbs.length) % thumbs.length;
      if (nextIdx === currentIdx) return;
      currentIdx = nextIdx;
      const targetSrc = thumbs[currentIdx].getAttribute("data-ig-thumb") || "";
      if (!targetSrc) return;

      mainImg.classList.add("is-switching");
      window.setTimeout(function () {
        mainImg.src = targetSrc;
        mainImg.classList.remove("is-switching");
      }, reducedMotion ? 0 : 170);

      thumbs.forEach(function (t, i) {
        t.classList.toggle("active", i === currentIdx);
        t.setAttribute("aria-pressed", i === currentIdx ? "true" : "false");
      });
    }

    thumbs.forEach(function (t, i) {
      t.addEventListener("click", function () { goTo(i); });
    });
    if (prevBtn) prevBtn.addEventListener("click", function () { goTo(currentIdx - 1); });
    if (nextBtn) nextBtn.addEventListener("click", function () { goTo(currentIdx + 1); });

    // Touch swipe support on mobile
    let touchStartX = 0;
    mainImg.addEventListener("touchstart", function (e) {
      touchStartX = e.changedTouches && e.changedTouches[0] ? e.changedTouches[0].clientX : 0;
    }, { passive: true });
    mainImg.addEventListener("touchend", function (e) {
      const endX = e.changedTouches && e.changedTouches[0] ? e.changedTouches[0].clientX : 0;
      const delta = endX - touchStartX;
      if (Math.abs(delta) > 40) {
        goTo(delta < 0 ? currentIdx + 1 : currentIdx - 1);
      }
    }, { passive: true });
  });
}

document.addEventListener("DOMContentLoaded", initCatalog3DMotion);
document.addEventListener("turbo:load", initCatalog3DMotion);
