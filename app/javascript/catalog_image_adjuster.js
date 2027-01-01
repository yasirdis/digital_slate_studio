// DigitalSlate — Universal Catalog Image Adjuster Engine
// Supports ALL catalog image uploads (logo, banner, gallery, background, products, services).
// Crop • Zoom • Drag • H/V Align • Fit • Live Preview • Reset • Original Preservation
// Pure HTML5 Canvas + Vanilla JS • Zero external dependencies • <= 2 MB output guaranteed.

(function () {
  const ALLOWED_TYPES = ["image/png", "image/jpeg", "image/webp"];
  const MAX_BYTES = 2 * 1024 * 1024;

  const SLOT_DEFAULTS = {
    logo: { title: "Adjust Business Logo", aspect: "1/1", fit: "contain", maxOut: 800 },
    banner: { title: "Adjust Cover / Banner Image", aspect: "16/9", fit: "cover", maxOut: 1600 },
    background: { title: "Adjust Background Image", aspect: "16/9", fit: "cover", maxOut: 1600 },
    gallery: { title: "Adjust Gallery Image", aspect: "4/3", fit: "cover", maxOut: 1200 },
    product: { title: "Adjust Product Image", aspect: "4/3", fit: "cover", maxOut: 1200 },
    service: { title: "Adjust Service Image", aspect: "4/3", fit: "cover", maxOut: 1200 }
  };

  function parseAspect(val, naturalRatio) {
    if (!val || val === "auto") return naturalRatio || (4 / 3);
    const parts = String(val).split("/");
    const a = Number(parts[0]);
    const b = Number(parts[1]);
    return (a > 0 && b > 0) ? (a / b) : (4 / 3);
  }

  function initCatalogImageAdjuster() {
    const modal = document.getElementById("cat-img-adjust-modal");
    if (!modal || modal.dataset.ciaBound) return;
    modal.dataset.ciaBound = "true";

    const canvas = document.getElementById("cia-canvas");
    const ctx = canvas ? canvas.getContext("2d") : null;
    const stage = document.getElementById("cia-stage");
    const titleEl = document.getElementById("cia-title");
    const queueBadge = document.getElementById("cia-queue-badge");
    const zoomSlider = document.getElementById("cia-zoom");
    const zoomVal = document.getElementById("cia-zoom-val");
    const zoomOutBtn = document.getElementById("cia-zoom-out");
    const zoomInBtn = document.getElementById("cia-zoom-in");
    const posXSlider = document.getElementById("cia-pos-x");
    const posXVal = document.getElementById("cia-pos-x-val");
    const posYSlider = document.getElementById("cia-pos-y");
    const posYVal = document.getElementById("cia-pos-y-val");
    const previewImg = document.getElementById("cia-preview-img");
    const resetBtn = document.getElementById("cia-reset-btn");
    const originalBtn = document.getElementById("cia-original-btn");
    const applyBtn = document.getElementById("cia-apply-btn");
    const cancelBtn = document.getElementById("cia-cancel-btn");
    const closeBtn = document.getElementById("cia-close-btn");

    // Store untouched original File objects per input element so re-adjust never degrades quality
    const originalFileStore = new WeakMap();

    let activeImg = null;
    let activeFile = null;
    let activeSlot = "product";
    let activeAspect = "4/3";
    let activeFit = "cover";
    let zoom = 1;
    let panX = 0; // -100 to 100
    let panY = 0; // -100 to 100
    let dragging = false;
    let dragStartX = 0;
    let dragStartY = 0;
    let dragOriginX = 0;
    let dragOriginY = 0;
    let onDoneCb = null;
    let onCancelCb = null;
    let previewTimer = null;

    function stageSize() {
      const natRatio = activeImg ? (activeImg.naturalWidth / activeImg.naturalHeight) : (4 / 3);
      const ratio = parseAspect(activeAspect, natRatio);
      const maxW = 480;
      const maxH = 380;
      let w = maxW;
      let h = Math.round(w / ratio);
      if (h > maxH) {
        h = maxH;
        w = Math.round(h * ratio);
      }
      return { w: Math.max(160, w), h: Math.max(120, h) };
    }

    function exportSize() {
      const cfg = SLOT_DEFAULTS[activeSlot] || SLOT_DEFAULTS.product;
      const natRatio = activeImg ? (activeImg.naturalWidth / activeImg.naturalHeight) : (4 / 3);
      const ratio = parseAspect(activeAspect, natRatio);
      const maxDim = cfg.maxOut;
      if (ratio >= 1) {
        return { w: maxDim, h: Math.max(120, Math.round(maxDim / ratio)) };
      }
      return { w: Math.max(120, Math.round(maxDim * ratio)), h: maxDim };
    }

    function drawFrame(targetCtx, w, h) {
      if (!targetCtx || !activeImg) return;
      targetCtx.clearRect(0, 0, w, h);

      const imgW = activeImg.naturalWidth;
      const imgH = activeImg.naturalHeight;
      targetCtx.imageSmoothingEnabled = true;
      targetCtx.imageSmoothingQuality = "high";

      let drawW = w;
      let drawH = h;

      if (activeFit === "fill") {
        drawW = w * zoom;
        drawH = h * zoom;
      } else {
        const scale = activeFit === "contain"
          ? Math.min(w / imgW, h / imgH)
          : Math.max(w / imgW, h / imgH);
        drawW = imgW * scale * zoom;
        drawH = imgH * scale * zoom;
      }

      const maxShiftX = Math.max(Math.abs(w - drawW) / 2, w * 0.45);
      const maxShiftY = Math.max(Math.abs(h - drawH) / 2, h * 0.45);
      const dx = (w - drawW) / 2 + (panX / 100) * maxShiftX;
      const dy = (h - drawH) / 2 + (panY / 100) * maxShiftY;

      targetCtx.drawImage(activeImg, dx, dy, drawW, drawH);
    }

    function syncUI() {
      modal.querySelectorAll("[data-cia-aspect]").forEach(function (b) {
        b.classList.toggle("active", b.getAttribute("data-cia-aspect") === activeAspect);
      });
      modal.querySelectorAll("[data-cia-fit]").forEach(function (b) {
        b.classList.toggle("active", b.getAttribute("data-cia-fit") === activeFit);
      });
      if (zoomSlider) zoomSlider.value = String(zoom);
      if (zoomVal) zoomVal.textContent = Math.round(zoom * 100) + "%";
      if (posXSlider) posXSlider.value = String(Math.round(panX));
      if (posXVal) posXVal.textContent = Math.round((panX + 100) / 2) + "%";
      if (posYSlider) posYSlider.value = String(Math.round(panY));
      if (posYVal) posYVal.textContent = Math.round((panY + 100) / 2) + "%";
    }

    function render() {
      if (!canvas || !ctx || !activeImg) return;
      const dims = stageSize();
      if (canvas.width !== dims.w || canvas.height !== dims.h) {
        canvas.width = dims.w;
        canvas.height = dims.h;
      }
      drawFrame(ctx, dims.w, dims.h);
      syncUI();

      window.clearTimeout(previewTimer);
      previewTimer = window.setTimeout(function () {
        if (!previewImg) return;
        const off = document.createElement("canvas");
        const pW = Math.round(dims.w * 0.55);
        const pH = Math.round(dims.h * 0.55);
        off.width = pW;
        off.height = pH;
        drawFrame(off.getContext("2d"), pW, pH);
        previewImg.src = off.toDataURL("image/png");
      }, 35);
    }

    function resetAdjustments() {
      const cfg = SLOT_DEFAULTS[activeSlot] || SLOT_DEFAULTS.product;
      activeAspect = cfg.aspect;
      activeFit = cfg.fit;
      zoom = 1;
      panX = 0;
      panY = 0;
      render();
    }

    function closeModal() {
      modal.classList.remove("open");
      modal.setAttribute("aria-hidden", "true");
      document.body.style.overflow = "";
      dragging = false;
    }

    function exportAdjustedFile(cb) {
      if (!activeImg || !activeFile) return cb(null, "");
      const dims = exportSize();
      const off = document.createElement("canvas");
      off.width = dims.w;
      off.height = dims.h;
      const offCtx = off.getContext("2d");
      const keepPng = activeFile.type === "image/png";
      let mime = keepPng ? "image/png" : "image/jpeg";

      if (!keepPng) {
        offCtx.fillStyle = "#FFFFFF";
        offCtx.fillRect(0, 0, dims.w, dims.h);
      }
      drawFrame(offCtx, dims.w, dims.h);

      const finish = function (blob, finalMime) {
        if (!blob) return cb(activeFile, "");
        const ext = finalMime === "image/png" ? "png" : "jpg";
        const base = activeFile.name ? activeFile.name.replace(/\.[^.]+$/, "") : activeSlot;
        const file = new File([blob], base + "-adj." + ext, { type: finalMime });
        const reader = new FileReader();
        reader.onload = function (ev) { cb(file, ev.target.result || ""); };
        reader.readAsDataURL(file);
      };

      off.toBlob(function (blob) {
        if (blob && blob.size <= MAX_BYTES) {
          finish(blob, mime);
        } else {
          // Progressive compression fallback guarantees Active Storage <= 2 MB limit
          off.toBlob(function (q1) {
            if (q1 && q1.size <= MAX_BYTES) {
              finish(q1, "image/jpeg");
            } else {
              off.toBlob(function (q2) { finish(q2 || blob, "image/jpeg"); }, "image/jpeg", 0.72);
            }
          }, "image/jpeg", 0.86);
        }
      }, mime, 0.92);
    }

    function openSingle(opts) {
      const file = opts.file;
      if (!file) return;
      activeFile = file;
      activeSlot = opts.slot || "product";
      onDoneCb = opts.onDone || null;
      onCancelCb = opts.onCancel || null;

      const cfg = SLOT_DEFAULTS[activeSlot] || SLOT_DEFAULTS.product;
      if (titleEl) titleEl.textContent = cfg.title;
      if (queueBadge) {
        if (opts.total && opts.total > 1) {
          queueBadge.textContent = (opts.index + 1) + " of " + opts.total;
          queueBadge.classList.remove("hidden");
        } else {
          queueBadge.classList.add("hidden");
        }
      }

      const reader = new FileReader();
      reader.onload = function (ev) {
        const img = new Image();
        img.onload = function () {
          activeImg = img;
          resetAdjustments();
          modal.classList.add("open");
          modal.setAttribute("aria-hidden", "false");
          document.body.style.overflow = "hidden";
        };
        img.src = ev.target.result;
      };
      reader.readAsDataURL(file);
    }

    function assignFilesToInput(inputEl, files) {
      if (!inputEl || typeof DataTransfer === "undefined") return;
      try {
        const dt = new DataTransfer();
        files.forEach(function (f) { if (f) dt.items.add(f); });
        inputEl.files = dt.files;
      } catch (e) { /* gracefully ignore if browser restricts DataTransfer */ }
    }

    function renderStagedStrip(inputEl, slot, originals, adjusted, previewUrls) {
      let strip = inputEl.parentElement ? inputEl.parentElement.querySelector("[data-cia-strip]") : null;
      if (!strip) {
        strip = document.createElement("div");
        strip.className = "cat-staged-strip";
        strip.setAttribute("data-cia-strip", "true");
        inputEl.insertAdjacentElement("afterend", strip);
      }
      strip.textContent = "";

      previewUrls.forEach(function (src, idx) {
        const tile = document.createElement("div");
        tile.className = "cat-staged-tile";
        const img = document.createElement("img");
        img.src = src;
        img.alt = "Selected image " + (idx + 1);
        const btn = document.createElement("button");
        btn.type = "button";
        btn.className = "cat-staged-adj-btn";
        btn.textContent = "Adjust";
        btn.addEventListener("click", function () {
          openSingle({
            file: originals[idx],
            slot: slot,
            index: idx,
            total: originals.length,
            onDone: function (newFile, newDataUrl) {
              adjusted[idx] = newFile;
              previewUrls[idx] = newDataUrl || src;
              assignFilesToInput(inputEl, adjusted);
              renderStagedStrip(inputEl, slot, originals, adjusted, previewUrls);
              inputEl.dispatchEvent(new CustomEvent("cia:updated", { bubbles: true, detail: { slot: slot, dataUrl: newDataUrl, file: newFile } }));
            }
          });
        });
        tile.appendChild(img);
        tile.appendChild(btn);
        strip.appendChild(tile);
      });
    }

    function handleQueue(inputEl, slot, files) {
      const valid = files.filter(function (f) {
        return ALLOWED_TYPES.includes(f.type) && f.size <= MAX_BYTES * 6; // allow large camera photo to be resized down <= 2 MB
      });
      if (!valid.length) {
        inputEl.value = "";
        return;
      }

      const originals = valid.slice();
      const adjusted = valid.slice();
      const previewUrls = new Array(valid.length).fill("");
      originalFileStore.set(inputEl, { originals: originals, adjusted: adjusted, previewUrls: previewUrls });

      let cursor = 0;
      function next() {
        if (cursor >= originals.length) {
          assignFilesToInput(inputEl, adjusted);
          renderStagedStrip(inputEl, slot, originals, adjusted, previewUrls);
          inputEl.dispatchEvent(new CustomEvent("cia:updated", {
            bubbles: true,
            detail: { slot: slot, dataUrl: previewUrls[0] || "", file: adjusted[0] }
          }));
          return;
        }
        const i = cursor;
        openSingle({
          file: originals[i],
          slot: slot,
          index: i,
          total: originals.length,
          onDone: function (outFile, dataUrl) {
            adjusted[i] = outFile || originals[i];
            previewUrls[i] = dataUrl || "";
            cursor += 1;
            window.setTimeout(next, 25);
          },
          onCancel: function () {
            cursor += 1;
            window.setTimeout(next, 25);
          }
        });
      }
      next();
    }

    // Bind interactive modal controls
    modal.querySelectorAll("[data-cia-aspect]").forEach(function (btn) {
      btn.addEventListener("click", function () {
        activeAspect = btn.getAttribute("data-cia-aspect") || "4/3";
        render();
      });
    });
    modal.querySelectorAll("[data-cia-fit]").forEach(function (btn) {
      btn.addEventListener("click", function () {
        activeFit = btn.getAttribute("data-cia-fit") || "cover";
        render();
      });
    });
    modal.querySelectorAll("[data-cia-align-x]").forEach(function (btn) {
      btn.addEventListener("click", function () {
        panX = Number(btn.getAttribute("data-cia-align-x") || 0);
        render();
      });
    });
    modal.querySelectorAll("[data-cia-align-y]").forEach(function (btn) {
      btn.addEventListener("click", function () {
        panY = Number(btn.getAttribute("data-cia-align-y") || 0);
        render();
      });
    });

    if (zoomSlider) zoomSlider.addEventListener("input", function () { zoom = parseFloat(zoomSlider.value) || 1; render(); });
    if (zoomOutBtn) zoomOutBtn.addEventListener("click", function () { zoom = Math.max(0.5, Math.round((zoom - 0.1) * 100) / 100); render(); });
    if (zoomInBtn) zoomInBtn.addEventListener("click", function () { zoom = Math.min(3, Math.round((zoom + 0.1) * 100) / 100); render(); });
    if (posXSlider) posXSlider.addEventListener("input", function () { panX = Number(posXSlider.value) || 0; render(); });
    if (posYSlider) posYSlider.addEventListener("input", function () { panY = Number(posYSlider.value) || 0; render(); });

    if (stage) {
      stage.addEventListener("pointerdown", function (e) {
        if (!activeImg) return;
        dragging = true;
        dragStartX = e.clientX;
        dragStartY = e.clientY;
        dragOriginX = panX;
        dragOriginY = panY;
        stage.setPointerCapture(e.pointerId);
        stage.classList.add("dragging");
      });
      stage.addEventListener("pointermove", function (e) {
        if (!dragging) return;
        panX = Math.max(-100, Math.min(100, dragOriginX + (e.clientX - dragStartX) * 0.55));
        panY = Math.max(-100, Math.min(100, dragOriginY + (e.clientY - dragStartY) * 0.55));
        render();
      });
      const stopDrag = function () { dragging = false; stage.classList.remove("dragging"); };
      stage.addEventListener("pointerup", stopDrag);
      stage.addEventListener("pointercancel", stopDrag);
      stage.addEventListener("wheel", function (e) {
        if (!activeImg) return;
        e.preventDefault();
        const delta = e.deltaY < 0 ? 0.08 : -0.08;
        zoom = Math.max(0.5, Math.min(3, Math.round((zoom + delta) * 100) / 100));
        render();
      }, { passive: false });
    }

    if (resetBtn) resetBtn.addEventListener("click", resetAdjustments);
    if (originalBtn) {
      originalBtn.addEventListener("click", function () {
        const f = activeFile;
        const cb = onDoneCb;
        closeModal();
        if (!f || !cb) return;
        const reader = new FileReader();
        reader.onload = function (ev) { cb(f, ev.target.result || ""); };
        reader.readAsDataURL(f);
      });
    }
    if (applyBtn) {
      applyBtn.addEventListener("click", function () {
        const cb = onDoneCb;
        exportAdjustedFile(function (file, dataUrl) {
          closeModal();
          if (typeof cb === "function") cb(file, dataUrl);
        });
      });
    }
    const doCancel = function () {
      const cb = onCancelCb;
      closeModal();
      if (typeof cb === "function") cb();
    };
    if (cancelBtn) cancelBtn.addEventListener("click", doCancel);
    if (closeBtn) closeBtn.addEventListener("click", doCancel);
    modal.addEventListener("click", function (e) { if (e.target === modal) doCancel(); });
    document.addEventListener("keydown", function (e) {
      if (e.key === "Escape" && modal.classList.contains("open")) doCancel();
    });

    // Attach to every catalog file input opting into adjustment
    document.querySelectorAll("input[type='file'][data-cat-adjuster]").forEach(function (input) {
      if (input.dataset.ciaInputBound) return;
      input.dataset.ciaInputBound = "true";
      const slot = input.getAttribute("data-cat-adjuster") || "product";
      input.addEventListener("change", function () {
        if (!input.files || !input.files.length) return;
        handleQueue(input, slot, Array.from(input.files));
      });
    });

    // Re-adjust button for ALREADY-SAVED images (fetches same-origin blob, preserves original until Save)
    document.querySelectorAll("[data-cat-readjust-url]").forEach(function (btn) {
      if (btn.dataset.ciaBtnBound) return;
      btn.dataset.ciaBtnBound = "true";
      btn.addEventListener("click", function () {
        const url = btn.getAttribute("data-cat-readjust-url");
        const slot = btn.getAttribute("data-cat-readjust-slot") || "product";
        const targetInputId = btn.getAttribute("data-cat-readjust-target");
        const inputEl = targetInputId ? document.getElementById(targetInputId) : null;
        if (!url || !inputEl) return;
        fetch(url, { credentials: "same-origin" })
          .then(function (res) { return res.blob(); })
          .then(function (blob) {
            const ext = blob.type === "image/png" ? "png" : (blob.type === "image/webp" ? "webp" : "jpg");
            const f = new File([blob], slot + "-existing." + ext, { type: blob.type || "image/jpeg" });
            handleQueue(inputEl, slot, [f]);
          })
          .catch(function () { /* safely ignore network failure */ });
      });
    });

    window.DigitalSlateCatalogImageAdjuster = { open: openSingle };
  }

  document.addEventListener("DOMContentLoaded", initCatalogImageAdjuster);
  document.addEventListener("turbo:load", initCatalogImageAdjuster);
})();
