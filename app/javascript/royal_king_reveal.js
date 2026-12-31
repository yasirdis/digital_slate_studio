// DigitalSlate — Royal King Neon 3D Card Reveal & Uranium Particle Burst
// Bound safely on DOMContentLoaded / turbo:load; zero inline onclick handlers.

function initRoyalKingReveal() {
  const prefersReducedMotion = window.matchMedia && window.matchMedia("(prefers-reduced-motion: reduce)").matches;

  document.querySelectorAll("[data-rk-root]").forEach(function (root) {
    if (root.dataset.rkBound) return;
    root.dataset.rkBound = "true";

    const card3d = root.querySelector("[data-rk-card-3d]");
    const btnSkip = root.querySelector("[data-rk-skip]");
    const btnReplay = root.querySelector("[data-rk-replay]");
    const canvas = root.querySelector("[data-rk-canvas]");
    const ctx = canvas ? canvas.getContext("2d") : null;
    const autoplay = root.getAttribute("data-rk-autoplay") === "true";

    let flipTimer = null;
    let finishTimer = null;
    let burstTimer = null;
    let particles = [];
    let rafId = null;

    function resizeCanvas() {
      if (!canvas) return;
      canvas.width = window.innerWidth;
      canvas.height = window.innerHeight;
    }

    function spawnBurst() {
      if (!ctx || !canvas || prefersReducedMotion) return;
      resizeCanvas();
      const cx = canvas.width / 2;
      const cy = canvas.height / 2;
      const greens = ["#39FF14", "#A7FF83", "#0B8F45"];
      particles = [];

      for (let i = 0; i < 42; i++) {
        const angle = (Math.PI * 2 * i) / 42 + (Math.random() - 0.5) * 0.25;
        const speed = 2.2 + Math.random() * 5.2;
        const isRed = Math.random() < 0.22;
        particles.push({
          x: cx + (Math.random() - 0.5) * 140,
          y: cy + (Math.random() - 0.5) * 200,
          vx: Math.cos(angle) * speed,
          vy: Math.sin(angle) * speed,
          radius: isRed ? 2.2 + Math.random() * 1.5 : 1.6 + Math.random() * 2.2,
          alpha: 1,
          decay: 0.014 + Math.random() * 0.015,
          color: isRed ? "#8B1E32" : greens[Math.floor(Math.random() * greens.length)]
        });
      }

      if (rafId) cancelAnimationFrame(rafId);
      animateParticles();
    }

    function animateParticles() {
      if (!ctx || !canvas) return;
      ctx.clearRect(0, 0, canvas.width, canvas.height);

      for (let i = particles.length - 1; i >= 0; i--) {
        const p = particles[i];
        p.x += p.vx;
        p.y += p.vy;
        p.vx *= 0.975;
        p.vy *= 0.975;
        p.alpha -= p.decay;

        if (p.alpha <= 0) {
          particles.splice(i, 1);
          continue;
        }

        ctx.save();
        ctx.globalAlpha = p.alpha;
        ctx.fillStyle = p.color;
        ctx.shadowBlur = 10;
        ctx.shadowColor = p.color;
        ctx.beginPath();
        ctx.arc(p.x, p.y, p.radius, 0, Math.PI * 2);
        ctx.fill();
        ctx.restore();
      }

      if (particles.length > 0) {
        rafId = requestAnimationFrame(animateParticles);
      }
    }

    function clearTimers() {
      clearTimeout(flipTimer);
      clearTimeout(finishTimer);
      clearTimeout(burstTimer);
    }

    function revealImmediately() {
      clearTimers();
      if (card3d) {
        card3d.classList.remove("is-flipping");
        card3d.classList.add("is-revealed");
      }
      if (btnSkip) btnSkip.classList.add("hidden");
      if (btnReplay) btnReplay.classList.remove("hidden");
    }

    function startRevealSequence() {
      if (prefersReducedMotion) {
        revealImmediately();
        return;
      }
      clearTimers();
      if (card3d) {
        card3d.classList.remove("is-revealed", "is-flipping");
        void card3d.offsetWidth;
      }
      if (btnSkip) btnSkip.classList.remove("hidden");
      if (btnReplay) btnReplay.classList.add("hidden");

      flipTimer = setTimeout(function () {
        if (card3d) card3d.classList.add("is-flipping");
        burstTimer = setTimeout(spawnBurst, 420);
      }, 280);

      finishTimer = setTimeout(revealImmediately, 2680);
    }

    if (btnSkip) btnSkip.addEventListener("click", revealImmediately);
    if (btnReplay) btnReplay.addEventListener("click", startRevealSequence);
    if (canvas) window.addEventListener("resize", resizeCanvas);

    document.addEventListener("turbo:before-cache", function () {
      clearTimers();
      if (rafId) cancelAnimationFrame(rafId);
    }, { once: true });

    if (autoplay && !prefersReducedMotion) {
      resizeCanvas();
      startRevealSequence();
    } else {
      revealImmediately();
    }
  });
}

document.addEventListener("DOMContentLoaded", initRoyalKingReveal);
document.addEventListener("turbo:load", initRoyalKingReveal);
