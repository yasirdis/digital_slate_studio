// DigitalSlate — Live Generative Art, Festival Particles & Interactive Turntable Engine
// Pure vanilla JS • Zero external dependencies • Reduced-motion compliant • Mobile-safe
// Supports 21 distinct procedural Canvas 2D effects + interactive 3D turntable drag.

(function () {
  const activeLoops = [];

  function stopAllFx() {
    while (activeLoops.length) {
      const cleanup = activeLoops.pop();
      try { cleanup(); } catch (e) { /* noop */ }
    }
  }

  function createRng(seed) {
    let s = seed % 2147483647;
    if (s <= 0) s += 2147483646;
    return function () {
      s = (s * 16807) % 2147483647;
      return (s - 1) / 2147483646;
    };
  }

  function mountCanvasFx(canvas, fxType, reducedMotion) {
    const ctx = canvas.getContext("2d");
    if (!ctx) return function () {};

    let w = 0;
    let h = 0;
    let dpr = 1;
    let rafId = null;
    let running = false;
    let visible = true;
    let frame = 0;
    const pointer = { x: 0.5, y: 0.45, active: false };
    const rand = createRng(fxType.length * 919 + 42);

    function resize() {
      const rect = canvas.parentElement ? canvas.parentElement.getBoundingClientRect() : canvas.getBoundingClientRect();
      w = Math.max(300, Math.round(rect.width || window.innerWidth));
      h = Math.max(300, Math.round(rect.height || 680));
      dpr = Math.min(window.devicePixelRatio || 1, 1.75);
      canvas.width = Math.round(w * dpr);
      canvas.height = Math.round(h * dpr);
      ctx.setTransform(dpr, 0, 0, dpr, 0, 0);
    }

    resize();
    const compact = w < 640;
    const pScale = compact ? 0.55 : 1;

    // --- Shared particle generators per effect ---
    const particles = [];
    const rockets = [];
    const sparks = [];

    function seedParticles() {
      particles.length = 0;
      let count = 36;
      if (fxType === "snowfall") count = Math.round(68 * pScale);
      else if (fxType === "holi_powder") count = Math.round(30 * pScale);
      else if (fxType === "diwali_sparkles" || fxType === "eid_stars" || fxType === "gold_dust") count = Math.round(48 * pScale);
      else if (fxType === "festive_confetti" || fxType === "tricolor_petals") count = Math.round(52 * pScale);
      else if (fxType === "petal_shower") count = Math.round(34 * pScale);
      else if (fxType === "kites") count = Math.max(4, Math.round(7 * pScale));
      else if (fxType === "floating_hearts") count = Math.round(22 * pScale);
      else if (fxType === "champagne_bokeh") count = Math.round(24 * pScale);
      else if (fxType === "harmonic_lattice") count = Math.round(58 * pScale);
      else if (fxType === "floating_spores" || fxType === "wheat_motes") count = Math.round(42 * pScale);
      else if (fxType === "dust_haze") count = Math.round(44 * pScale);
      else if (fxType === "starfield_drift") count = Math.round(90 * pScale);

      const palettes = {
        holi_powder: ["#EC4899", "#06B6D4", "#FACC15", "#22C55E", "#A855F7", "#F97316"],
        diwali_sparkles: ["#FDE68A", "#F59E0B", "#FB923C", "#FFFFFF", "#FB7185"],
        eid_stars: ["#FDE68A", "#D4AF37", "#6EE7B7", "#FFFFFF"],
        festive_confetti: ["#F59E0B", "#EC4899", "#A855F7", "#22D3EE", "#FDE047"],
        gold_dust: ["#F59E0B", "#FDE68A", "#D97706", "#FB7185"],
        petal_shower: ["#F97316", "#FACC15", "#EA580C", "#FB7185", "#FDE047"],
        tricolor_petals: ["#F97316", "#FFFFFF", "#22C55E"],
        kites: ["#F97316", "#EC4899", "#EAB308", "#8B5CF6", "#10B981", "#EF4444"],
        floating_hearts: ["#E11D48", "#FB7185", "#F472B6", "#FDA4AF"],
        champagne_bokeh: ["#E7C98F", "#F5E6C8", "#D4AF37", "#C7D8C5"],
        floating_spores: ["#34D399", "#6EE7B7", "#FBBF24", "#A7F3D0"],
        wheat_motes: ["#EAB308", "#FACC15", "#CA8A04", "#84CC16"]
      };
      const pal = palettes[fxType] || ["#FFFFFF"];

      for (let i = 0; i < count; i++) {
        particles.push({
          x: rand() * w,
          y: rand() * h,
          vx: (rand() - 0.5) * (fxType === "dust_haze" ? 0.55 : 0.6),
          vy: (rand() * 0.8 + 0.25),
          r: rand() * (fxType === "holi_powder" ? 36 : fxType === "champagne_bokeh" ? 26 : 5) + 2,
          a: rand() * 0.65 + 0.25,
          phase: rand() * Math.PI * 2,
          rot: rand() * Math.PI * 2,
          vrot: (rand() - 0.5) * 0.04,
          color: pal[i % pal.length],
          depth: rand() * 0.8 + 0.35
        });
      }
    }

    seedParticles();

    function drawHeart(x, y, size) {
      ctx.beginPath();
      const s = size * 0.55;
      ctx.moveTo(x, y + s * 0.6);
      ctx.bezierCurveTo(x - s * 1.4, y - s * 0.2, x - s * 0.7, y - s * 1.4, x, y - s * 0.45);
      ctx.bezierCurveTo(x + s * 0.7, y - s * 1.4, x + s * 1.4, y - s * 0.2, x, y + s * 0.6);
      ctx.fill();
    }

    function drawStar(x, y, r) {
      ctx.beginPath();
      for (let i = 0; i < 4; i++) {
        const ang = (i * Math.PI) / 2;
        ctx.lineTo(x + Math.cos(ang) * r, y + Math.sin(ang) * r);
        ctx.lineTo(x + Math.cos(ang + Math.PI / 4) * (r * 0.28), y + Math.sin(ang + Math.PI / 4) * (r * 0.28));
      }
      ctx.closePath();
      ctx.fill();
    }

    function drawTreeBranch(x, y, len, angle, depth, sway) {
      if (depth === 0 || len < 5) return;
      const ex = x + Math.cos(angle) * len;
      const ey = y + Math.sin(angle) * len;
      ctx.beginPath();
      ctx.moveTo(x, y);
      ctx.lineTo(ex, ey);
      ctx.lineWidth = Math.max(0.8, depth * 0.9);
      ctx.strokeStyle = depth <= 2
        ? "rgba(245, 158, 11, 0.52)"
        : "rgba(45, 212, 191, " + (0.14 + depth * 0.055).toFixed(2) + ")";
      ctx.stroke();

      if (depth <= 2) {
        ctx.beginPath();
        ctx.arc(ex, ey, depth === 1 ? 3.2 : 2.2, 0, Math.PI * 2);
        ctx.fillStyle = depth === 1 ? "rgba(251, 191, 36, 0.65)" : "rgba(45, 212, 191, 0.45)";
        ctx.fill();
      }
      const spread = 0.34 + (pointer.x - 0.5) * 0.22;
      drawTreeBranch(ex, ey, len * 0.74, angle - spread + sway, depth - 1, sway * 0.85);
      drawTreeBranch(ex, ey, len * 0.74, angle + spread + sway, depth - 1, sway * 0.85);
    }

    function spawnFirework() {
      const colors = ["#F59E0B", "#FDE047", "#FB7185", "#38BDF8", "#A78BFA", "#34D399"];
      rockets.push({
        x: w * (0.15 + Math.random() * 0.7),
        y: Math.min(h, window.innerHeight * 0.85),
        tx: 0,
        ty: 60 + Math.random() * Math.min(h * 0.34, 280),
        vy: -(4.8 + Math.random() * 2.2),
        color: colors[Math.floor(Math.random() * colors.length)]
      });
    }

    function renderFrame(t) {
      frame += 1;
      ctx.clearRect(0, 0, w, h);

      if (fxType === "snowfall") {
        particles.forEach(function (p) {
          p.y += p.vy * p.depth * 1.1;
          p.x += Math.sin(t * 0.001 + p.phase) * 0.55;
          if (p.y > h + 8) { p.y = -8; p.x = Math.random() * w; }
          if (p.x > w + 8) p.x = -8;
          if (p.x < -8) p.x = w + 8;
          ctx.beginPath();
          ctx.arc(p.x, p.y, p.r * 0.62, 0, Math.PI * 2);
          ctx.fillStyle = "rgba(255,255,255," + (p.a * 0.85).toFixed(2) + ")";
          ctx.fill();
        });
      } else if (fxType === "holi_powder") {
        particles.forEach(function (p) {
          p.x += Math.sin(t * 0.0005 + p.phase) * 0.45;
          p.y += Math.cos(t * 0.0004 + p.phase) * 0.35;
          const pulse = 0.88 + Math.sin(t * 0.0016 + p.phase) * 0.16;
          const rad = p.r * pulse;
          const grad = ctx.createRadialGradient(p.x, p.y, 0, p.x, p.y, rad);
          grad.addColorStop(0, p.color + "55");
          grad.addColorStop(0.55, p.color + "22");
          grad.addColorStop(1, p.color + "00");
          ctx.beginPath();
          ctx.arc(p.x, p.y, rad, 0, Math.PI * 2);
          ctx.fillStyle = grad;
          ctx.fill();
        });
      } else if (fxType === "diwali_sparkles" || fxType === "eid_stars" || fxType === "gold_dust") {
        particles.forEach(function (p) {
          p.y -= p.vy * (fxType === "eid_stars" ? 0.12 : 0.42);
          p.x += Math.sin(t * 0.0012 + p.phase) * 0.25;
          if (p.y < -12) { p.y = h + 12; p.x = Math.random() * w; }
          const tw = 0.35 + Math.abs(Math.sin(t * 0.002 + p.phase)) * 0.65;
          ctx.save();
          ctx.globalAlpha = p.a * tw;
          ctx.fillStyle = p.color;
          if (fxType === "eid_stars" || p.r > 4.5) {
            drawStar(p.x, p.y, p.r * 1.4);
          } else {
            ctx.beginPath();
            ctx.arc(p.x, p.y, p.r * 0.55, 0, Math.PI * 2);
            ctx.fill();
          }
          ctx.restore();
        });
      } else if (fxType === "fireworks") {
        if (frame % (compact ? 68 : 44) === 1 && rockets.length < 4) spawnFirework();
        for (let i = rockets.length - 1; i >= 0; i--) {
          const rk = rockets[i];
          rk.y += rk.vy;
          ctx.beginPath();
          ctx.arc(rk.x, rk.y, 2.4, 0, Math.PI * 2);
          ctx.fillStyle = rk.color;
          ctx.fill();
          if (rk.y <= rk.ty) {
            const burst = compact ? 18 : 28;
            for (let b = 0; b < burst; b++) {
              const ang = (Math.PI * 2 * b) / burst + Math.random() * 0.18;
              const spd = 1.4 + Math.random() * 2.6;
              sparks.push({
                x: rk.x, y: rk.y,
                vx: Math.cos(ang) * spd,
                vy: Math.sin(ang) * spd,
                life: 1,
                decay: 0.014 + Math.random() * 0.01,
                color: rk.color
              });
            }
            rockets.splice(i, 1);
          }
        }
        for (let j = sparks.length - 1; j >= 0; j--) {
          const sp = sparks[j];
          sp.x += sp.vx;
          sp.y += sp.vy;
          sp.vy += 0.032;
          sp.vx *= 0.985;
          sp.life -= sp.decay;
          if (sp.life <= 0) { sparks.splice(j, 1); continue; }
          ctx.save();
          ctx.globalAlpha = Math.max(0, sp.life);
          ctx.fillStyle = sp.color;
          ctx.beginPath();
          ctx.arc(sp.x, sp.y, 2.1, 0, Math.PI * 2);
          ctx.fill();
          ctx.restore();
        }
      } else if (fxType === "festive_confetti" || fxType === "tricolor_petals" || fxType === "petal_shower") {
        particles.forEach(function (p) {
          p.y += p.vy * 0.95;
          p.x += Math.sin(t * 0.0014 + p.phase) * 0.7;
          p.rot += p.vrot;
          if (p.y > h + 16) { p.y = -16; p.x = Math.random() * w; }
          ctx.save();
          ctx.translate(p.x, p.y);
          ctx.rotate(p.rot);
          ctx.globalAlpha = p.a * 0.8;
          ctx.fillStyle = p.color;
          if (fxType === "petal_shower") {
            ctx.beginPath();
            ctx.ellipse(0, 0, p.r * 1.1, p.r * 0.55, 0, 0, Math.PI * 2);
            ctx.fill();
          } else {
            ctx.fillRect(-p.r * 0.8, -p.r * 0.35, p.r * 1.6, p.r * 0.7);
          }
          ctx.restore();
        });
      } else if (fxType === "kites") {
        particles.forEach(function (p, idx) {
          const speed = 0.25 + p.depth * 0.35;
          p.x += speed;
          p.y += Math.sin(t * 0.0012 + p.phase) * 0.45;
          if (p.x > w + 50) { p.x = -50; p.y = 40 + rand() * (h * 0.55); }
          const sz = (14 + (idx % 3) * 6) * (compact ? 0.8 : 1);
          ctx.save();
          ctx.translate(p.x, p.y);
          ctx.rotate(Math.sin(t * 0.002 + p.phase) * 0.14 + 0.18);
          ctx.globalAlpha = 0.72;
          // Kite diamond
          ctx.beginPath();
          ctx.moveTo(0, -sz);
          ctx.lineTo(sz * 0.8, 0);
          ctx.lineTo(0, sz);
          ctx.lineTo(-sz * 0.8, 0);
          ctx.closePath();
          ctx.fillStyle = p.color;
          ctx.fill();
          ctx.strokeStyle = "rgba(255,255,255,0.65)";
          ctx.lineWidth = 1;
          ctx.stroke();
          // Cross spars
          ctx.beginPath();
          ctx.moveTo(0, -sz);
          ctx.lineTo(0, sz);
          ctx.moveTo(-sz * 0.8, 0);
          ctx.lineTo(sz * 0.8, 0);
          ctx.stroke();
          // Fluttering tail
          ctx.beginPath();
          ctx.moveTo(0, sz);
          ctx.quadraticCurveTo(Math.sin(t * 0.008 + p.phase) * 12, sz + 14, Math.cos(t * 0.007 + p.phase) * 10, sz + 30);
          ctx.strokeStyle = p.color;
          ctx.stroke();
          ctx.restore();
        });
      } else if (fxType === "sun_rays") {
        const cx = w * 0.5;
        const cy = 40;
        const rays = 14;
        ctx.save();
        ctx.translate(cx, cy);
        ctx.rotate(t * 0.00008);
        for (let r = 0; r < rays; r++) {
          ctx.rotate((Math.PI * 2) / rays);
          ctx.beginPath();
          ctx.moveTo(0, 0);
          ctx.lineTo(-28, Math.max(w, h) * 0.75);
          ctx.lineTo(28, Math.max(w, h) * 0.75);
          ctx.closePath();
          ctx.fillStyle = "rgba(249, 115, 22, 0.055)";
          ctx.fill();
        }
        ctx.restore();
      } else if (fxType === "tricolor_ribbons") {
        const bands = [
          { y: h * 0.14, amp: 18, color: "rgba(249, 115, 22, 0.13)" },
          { y: h * 0.21, amp: 14, color: "rgba(255, 255, 255, 0.22)" },
          { y: h * 0.28, amp: 18, color: "rgba(21, 128, 61, 0.12)" }
        ];
        bands.forEach(function (b, i) {
          ctx.beginPath();
          for (let x = 0; x <= w; x += 24) {
            const yy = b.y + Math.sin(x * 0.006 + t * 0.001 + i) * b.amp;
            if (x === 0) ctx.moveTo(x, yy);
            else ctx.lineTo(x, yy);
          }
          ctx.lineWidth = 22;
          ctx.strokeStyle = b.color;
          ctx.stroke();
        });
      } else if (fxType === "floating_hearts") {
        particles.forEach(function (p) {
          p.y -= p.vy * 0.52;
          p.x += Math.sin(t * 0.0012 + p.phase) * 0.45;
          if (p.y < -20) { p.y = h + 20; p.x = Math.random() * w; }
          ctx.save();
          ctx.globalAlpha = p.a * 0.48;
          ctx.fillStyle = p.color;
          drawHeart(p.x, p.y, p.r * 2.4 + 4);
          ctx.restore();
        });
      } else if (fxType === "champagne_bokeh") {
        particles.forEach(function (p) {
          p.y -= p.vy * 0.28;
          p.x += Math.sin(t * 0.0007 + p.phase) * 0.28;
          if (p.y < -p.r) { p.y = h + p.r; p.x = Math.random() * w; }
          const grad = ctx.createRadialGradient(p.x, p.y, 0, p.x, p.y, p.r);
          grad.addColorStop(0, p.color + "38");
          grad.addColorStop(0.75, p.color + "14");
          grad.addColorStop(1, p.color + "00");
          ctx.beginPath();
          ctx.arc(p.x, p.y, p.r, 0, Math.PI * 2);
          ctx.fillStyle = grad;
          ctx.fill();
        });
      } else if (fxType === "wheat_motes" || fxType === "floating_spores") {
        particles.forEach(function (p) {
          p.y -= p.vy * 0.35;
          p.x += Math.sin(t * 0.001 + p.phase) * 0.5;
          if (p.y < -12) { p.y = h + 12; p.x = Math.random() * w; }
          const pulse = 0.45 + Math.abs(Math.sin(t * 0.0018 + p.phase)) * 0.55;
          ctx.beginPath();
          ctx.arc(p.x, p.y, p.r * 0.72, 0, Math.PI * 2);
          ctx.fillStyle = p.color;
          ctx.globalAlpha = p.a * pulse * 0.7;
          ctx.fill();
          ctx.globalAlpha = 1;
        });
      } else if (fxType === "dust_haze") {
        particles.forEach(function (p) {
          p.x += p.vx + 0.22;
          p.y += Math.sin(t * 0.0005 + p.phase) * 0.2;
          if (p.x > w + 10) p.x = -10;
          ctx.beginPath();
          ctx.arc(p.x, p.y, p.r * 0.5, 0, Math.PI * 2);
          ctx.fillStyle = "rgba(186, 230, 253, " + (p.a * 0.35).toFixed(2) + ")";
          ctx.fill();
        });
      } else if (fxType === "starfield_drift") {
        particles.forEach(function (p) {
          p.y -= 0.08 * p.depth;
          if (p.y < -4) { p.y = h + 4; p.x = Math.random() * w; }
          const tw = 0.35 + Math.abs(Math.sin(t * 0.0015 + p.phase)) * 0.65;
          ctx.beginPath();
          ctx.arc(p.x, p.y, p.r * 0.34, 0, Math.PI * 2);
          ctx.fillStyle = "rgba(255, 255, 255, " + (tw * 0.72).toFixed(2) + ")";
          ctx.fill();
        });
      } else if (fxType === "math_tree") {
        const sway = Math.sin(t * 0.0008) * 0.045;
        const baseLen = Math.min(w * 0.12, h * 0.19, 130);
        const depth = compact ? 7 : 8;
        drawTreeBranch(w * 0.78, Math.min(h * 0.85, 620), baseLen, -Math.PI / 2 - 0.08, depth, sway);
        if (!compact) {
          drawTreeBranch(w * 0.18, Math.min(h * 0.88, 660), baseLen * 0.72, -Math.PI / 2 + 0.08, depth - 1, -sway);
        }
      } else if (fxType === "harmonic_lattice") {
        const mx = pointer.x * w;
        const my = pointer.y * h;
        const maxDist = compact ? 88 : 126;
        particles.forEach(function (p) {
          p.x += p.vx * 0.55;
          p.y += Math.cos(t * 0.0006 + p.phase) * 0.3;
          if (p.x < 0 || p.x > w) p.vx *= -1;
          if (p.y < 0 || p.y > h) p.y = (p.y + h) % h;
        });
        for (let i = 0; i < particles.length; i++) {
          const a = particles[i];
          for (let j = i + 1; j < particles.length; j++) {
            const b = particles[j];
            const dx = a.x - b.x;
            const dy = a.y - b.y;
            const dist = Math.hypot(dx, dy);
            if (dist < maxDist) {
              ctx.beginPath();
              ctx.moveTo(a.x, a.y);
              ctx.lineTo(b.x, b.y);
              ctx.strokeStyle = "rgba(129, 140, 248, " + ((1 - dist / maxDist) * 0.28).toFixed(2) + ")";
              ctx.lineWidth = 0.8;
              ctx.stroke();
            }
          }
          if (pointer.active) {
            const pd = Math.hypot(a.x - mx, a.y - my);
            if (pd < maxDist * 1.35) {
              ctx.beginPath();
              ctx.moveTo(a.x, a.y);
              ctx.lineTo(mx, my);
              ctx.strokeStyle = "rgba(56, 189, 248, " + ((1 - pd / (maxDist * 1.35)) * 0.45).toFixed(2) + ")";
              ctx.stroke();
            }
          }
          ctx.beginPath();
          ctx.arc(a.x, a.y, 2.2, 0, Math.PI * 2);
          ctx.fillStyle = "rgba(165, 180, 252, 0.72)";
          ctx.fill();
        }
      } else if (fxType === "orbital_flow") {
        const lines = compact ? 7 : 12;
        for (let i = 0; i < lines; i++) {
          ctx.beginPath();
          const baseY = (h / (lines + 1)) * (i + 1);
          const color = i % 2 === 0 ? "rgba(251, 113, 133, 0.16)" : "rgba(34, 211, 238, 0.16)";
          for (let x = 0; x <= w; x += 20) {
            const y = baseY +
              Math.sin(x * 0.0045 + t * 0.0007 + i * 0.6) * 28 +
              Math.cos(x * 0.002 + t * 0.0005 + (pointer.x - 0.5) * 3) * 18;
            if (x === 0) ctx.moveTo(x, y);
            else ctx.lineTo(x, y);
          }
          ctx.strokeStyle = color;
          ctx.lineWidth = 1.6;
          ctx.stroke();
        }
      }
    }

    function loop(ts) {
      if (!running) return;
      if (visible && !document.hidden) renderFrame(ts || 0);
      rafId = window.requestAnimationFrame(loop);
    }

    const onPointerMove = function (e) {
      const rect = canvas.getBoundingClientRect();
      if (!rect.width || !rect.height) return;
      pointer.x = Math.max(0, Math.min(1, (e.clientX - rect.left) / rect.width));
      pointer.y = Math.max(0, Math.min(1, (e.clientY - rect.top) / rect.height));
      pointer.active = true;
    };
    const onResize = function () {
      resize();
      seedParticles();
      if (reducedMotion) renderFrame(0);
    };
    window.addEventListener("resize", onResize, { passive: true });
    if (canvas.parentElement) {
      canvas.parentElement.addEventListener("pointermove", onPointerMove, { passive: true });
    }

    let io = null;
    if ("IntersectionObserver" in window) {
      io = new IntersectionObserver(function (entries) {
        visible = entries.some(function (en) { return en.isIntersecting; });
      }, { threshold: 0.01 });
      io.observe(canvas);
    }

    if (reducedMotion) {
      renderFrame(1800);
    } else {
      running = true;
      rafId = window.requestAnimationFrame(loop);
    }

    return function cleanup() {
      running = false;
      if (rafId) window.cancelAnimationFrame(rafId);
      window.removeEventListener("resize", onResize);
      if (io) io.disconnect();
    };
  }

  function initTurntableStages() {
    document.querySelectorAll("[data-cat-turntable]").forEach(function (stage) {
      if (stage.dataset.catTurnBound) return;
      stage.dataset.catTurnBound = "true";

      const target = stage.querySelector(".cat-f3d-media-card");
      const badge = stage.querySelector("[data-turntable-angle]");
      if (!target) return;

      let angleY = 0;
      let dragging = false;
      let startX = 0;
      let startAngle = 0;

      const applyAngle = function (deg) {
        angleY = Math.max(-32, Math.min(32, deg));
        target.style.transform = "perspective(1100px) rotateY(" + angleY.toFixed(1) + "deg)";
        if (badge) badge.textContent = Math.round(angleY) + "°";
      };

      stage.addEventListener("pointerdown", function (e) {
        if (e.target.closest("button, a")) return;
        dragging = true;
        startX = e.clientX;
        startAngle = angleY;
        target.style.animation = "none";
      });
      window.addEventListener("pointermove", function (e) {
        if (!dragging) return;
        applyAngle(startAngle + (e.clientX - startX) * 0.22);
      });
      window.addEventListener("pointerup", function () {
        if (!dragging) return;
        dragging = false;
      });
    });
  }

  function initCatalogArtFx() {
    stopAllFx();
    const reducedMotion = window.matchMedia && window.matchMedia("(prefers-reduced-motion: reduce)").matches;

    document.querySelectorAll("canvas[data-cat-fx]").forEach(function (canvas) {
      const fxType = canvas.getAttribute("data-cat-fx") || "";
      if (!fxType) return;
      activeLoops.push(mountCanvasFx(canvas, fxType, reducedMotion));
    });

    initTurntableStages();
  }

  window.DigitalSlateCatalogFx = { reinit: initCatalogArtFx, stop: stopAllFx };
  document.addEventListener("DOMContentLoaded", initCatalogArtFx);
  document.addEventListener("turbo:load", initCatalogArtFx);
  document.addEventListener("turbo:before-cache", stopAllFx);
})();
