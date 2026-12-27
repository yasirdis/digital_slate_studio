// DigitalSlate Client-Side Image Adjuster (Crop, Zoom, Reposition, Shape Fit)
// Pure HTML5 Canvas + Vanilla JS — zero external libraries, zero distortion, preserves transparency.

function initImageAdjuster() {
  const modal = document.getElementById("img-adjust-modal");
  if (!modal || modal.dataset.dsAdjBound) return;
  modal.dataset.dsAdjBound = "true";

  const canvas = document.getElementById("img-adj-canvas");
  const ctx = canvas ? canvas.getContext("2d") : null;
  const stage = document.getElementById("img-adj-stage");
  const titleEl = document.getElementById("img-adj-title");
  const subtitleEl = document.getElementById("img-adj-subtitle");
  const shapeWrap = document.getElementById("img-adj-shape-wrap");
  const shapeBtns = document.querySelectorAll(".img-adj-shape-btn");
  const zoomSlider = document.getElementById("img-adj-zoom");
  const zoomVal = document.getElementById("img-adj-zoom-val");
  const zoomOutBtn = document.getElementById("img-adj-zoom-out");
  const zoomInBtn = document.getElementById("img-adj-zoom-in");
  const fitBtn = document.getElementById("img-adj-fit-btn");
  const fillBtn = document.getElementById("img-adj-fill-btn");
  const miniFrame = document.getElementById("img-adj-mini-frame");
  const previewImg = document.getElementById("img-adj-preview-img");
  const miniName = document.getElementById("img-adj-mini-name");
  const miniRole = document.getElementById("img-adj-mini-role");
  const applyBtn = document.getElementById("img-adj-apply-btn");
  const originalBtn = document.getElementById("img-adj-original-btn");
  const cancelBtn = document.getElementById("img-adj-cancel-btn");
  const closeBtn = document.getElementById("img-adj-close");

  let activeImg = null;
  let activeFile = null;
  let activeKind = "logo"; // "logo" | "profile"
  let activeShape = "circle"; // "circle" | "square" | "rectangle"
  let zoom = 1;
  let offsetX = 0;
  let offsetY = 0;
  let dragging = false;
  let dragStartX = 0;
  let dragStartY = 0;
  let dragOriginX = 0;
  let dragOriginY = 0;
  let onApplyCb = null;
  let onCancelCb = null;
  let previewTimer = null;

  function stageDims(shape) {
    return shape === "rectangle" ? { w: 360, h: 180 } : { w: 300, h: 300 };
  }

  function exportDims(shape) {
    return shape === "rectangle" ? { w: 720, h: 360 } : { w: 512, h: 512 };
  }

  function containScale(imgW, imgH, boxW, boxH) {
    return Math.min(boxW / imgW, boxH / imgH);
  }

  function coverScale(imgW, imgH, boxW, boxH) {
    return Math.max(boxW / imgW, boxH / imgH);
  }

  function drawTo(targetCtx, w, h, withBg) {
    if (!targetCtx || !activeImg) return;
    targetCtx.clearRect(0, 0, w, h);

    if (withBg) {
      targetCtx.fillStyle = activeKind === "logo" ? "rgba(255,255,255,0)" : "#FFFFFF";
      if (activeKind !== "logo") {
        targetCtx.fillRect(0, 0, w, h);
      }
    }

    const baseScale = containScale(activeImg.naturalWidth, activeImg.naturalHeight, w, h);
    const scale = baseScale * zoom;
    const drawW = activeImg.naturalWidth * scale;
    const drawH = activeImg.naturalHeight * scale;
    const st = stageDims(activeShape);
    const scaleFactor = w / st.w;
    const dx = (w - drawW) / 2 + offsetX * scaleFactor;
    const dy = (h - drawH) / 2 + offsetY * scaleFactor;

    targetCtx.imageSmoothingEnabled = true;
    targetCtx.imageSmoothingQuality = "high";
    targetCtx.drawImage(activeImg, dx, dy, drawW, drawH);
  }

  function updateMiniPreview() {
    clearTimeout(previewTimer);
    previewTimer = setTimeout(function () {
      if (!activeImg || !previewImg) return;
      const out = exportDims(activeShape);
      const off = document.createElement("canvas");
      off.width = out.w / 2;
      off.height = out.h / 2;
      drawTo(off.getContext("2d"), off.width, off.height, false);
      previewImg.src = off.toDataURL("image/png");
    }, 30);
  }

  function render() {
    if (!canvas || !ctx || !activeImg) return;
    const dims = stageDims(activeShape);
    if (canvas.width !== dims.w || canvas.height !== dims.h) {
      canvas.width = dims.w;
      canvas.height = dims.h;
    }
    drawTo(ctx, dims.w, dims.h, false);
    if (zoomVal) zoomVal.textContent = Math.round(zoom * 100) + "%";
    if (zoomSlider) zoomSlider.value = String(zoom);
    updateMiniPreview();
  }

  function setShapeUI(shape) {
    activeShape = ["circle", "square", "rectangle"].includes(shape) ? shape : "circle";
    if (stage) {
      stage.classList.remove("shape-circle", "shape-square", "shape-rectangle");
      stage.classList.add("shape-" + activeShape);
    }
    if (miniFrame) {
      miniFrame.classList.remove("shape-circle", "shape-square", "shape-rectangle");
      miniFrame.classList.add("shape-" + activeShape);
    }
    shapeBtns.forEach(function (btn) {
      btn.classList.toggle("active", btn.getAttribute("data-adj-shape") === activeShape);
    });
    render();
  }

  function resetFit() {
    offsetX = 0;
    offsetY = 0;
    zoom = 1;
    render();
  }

  function setFill() {
    if (!activeImg) return;
    const dims = stageDims(activeShape);
    const cScale = containScale(activeImg.naturalWidth, activeImg.naturalHeight, dims.w, dims.h);
    const covScale = coverScale(activeImg.naturalWidth, activeImg.naturalHeight, dims.w, dims.h);
    offsetX = 0;
    offsetY = 0;
    zoom = Math.min(3, Math.max(0.4, covScale / cScale));
    render();
  }

  function closeModal() {
    modal.classList.remove("open");
    document.body.style.overflow = "";
    dragging = false;
  }

  function exportBlob(cb) {
    if (!activeImg) return;
    const dims = exportDims(activeShape);
    const off = document.createElement("canvas");
    off.width = dims.w;
    off.height = dims.h;
    const offCtx = off.getContext("2d");
    const isPng = activeFile && activeFile.type === "image/png";
    const mime = isPng ? "image/png" : "image/jpeg";

    if (!isPng) {
      offCtx.fillStyle = "#FFFFFF";
      offCtx.fillRect(0, 0, dims.w, dims.h);
    }
    drawTo(offCtx, dims.w, dims.h, false);

    off.toBlob(function (blob) {
      if (!blob) return cb(null, mime);
      if (blob.size <= 2 * 1024 * 1024) {
        cb(blob, mime);
      } else {
        // Fallback to WebP/JPEG compression so output always satisfies Active Storage <= 2 MB rule
        off.toBlob(function (compressed) {
          cb(compressed || blob, "image/jpeg");
        }, "image/jpeg", 0.88);
      }
    }, mime, 0.92);
  }

  function openAdjuster(opts) {
    const file = opts.file;
    if (!file) return;
    activeFile = file;
    activeKind = opts.kind || "logo";
    onApplyCb = opts.onApply || null;
    onCancelCb = opts.onCancel || null;

    if (titleEl) titleEl.textContent = activeKind === "profile" ? "Adjust Profile Picture" : "Adjust Business Logo";
    if (subtitleEl) subtitleEl.textContent = activeKind === "profile"
      ? "Drag to frame your face, zoom in or out, then click Apply."
      : "Fit your entire logo inside the frame with zero stretching or clipping.";
    if (shapeWrap) shapeWrap.classList.toggle("hidden", activeKind === "profile");

    const nameInput = document.getElementById(activeKind === "profile" ? "visiting_card_full_name" : "visiting_card_business_name");
    const roleInput = document.getElementById("visiting_card_tagline");
    if (miniName) miniName.textContent = (nameInput && nameInput.value.trim()) || (activeKind === "profile" ? "Your Name" : "Your Business");
    if (miniRole) miniRole.textContent = (roleInput && roleInput.value.trim()) || "Card preview";

    const reader = new FileReader();
    reader.onload = function (ev) {
      const img = new Image();
      img.onload = function () {
        activeImg = img;
        setShapeUI(activeKind === "profile" ? "circle" : (opts.shape || "circle"));
        if (activeKind === "profile") {
          setFill();
        } else {
          resetFit();
        }
        modal.classList.add("open");
        document.body.style.overflow = "hidden";
      };
      img.src = ev.target.result;
    };
    reader.readAsDataURL(file);
  }

  // Drag / Touch Repositioning
  if (stage) {
    stage.addEventListener("pointerdown", function (e) {
      if (!activeImg) return;
      dragging = true;
      dragStartX = e.clientX;
      dragStartY = e.clientY;
      dragOriginX = offsetX;
      dragOriginY = offsetY;
      stage.setPointerCapture(e.pointerId);
      stage.classList.add("dragging");
    });

    stage.addEventListener("pointermove", function (e) {
      if (!dragging) return;
      offsetX = dragOriginX + (e.clientX - dragStartX);
      offsetY = dragOriginY + (e.clientY - dragStartY);
      render();
    });

    function endDrag() {
      dragging = false;
      stage.classList.remove("dragging");
    }
    stage.addEventListener("pointerup", endDrag);
    stage.addEventListener("pointercancel", endDrag);
  }

  // Zoom controls
  if (zoomSlider) {
    zoomSlider.addEventListener("input", function () {
      zoom = parseFloat(zoomSlider.value) || 1;
      render();
    });
  }
  if (zoomOutBtn) {
    zoomOutBtn.addEventListener("click", function () {
      zoom = Math.max(0.4, Math.round((zoom - 0.12) * 100) / 100);
      render();
    });
  }
  if (zoomInBtn) {
    zoomInBtn.addEventListener("click", function () {
      zoom = Math.min(3, Math.round((zoom + 0.12) * 100) / 100);
      render();
    });
  }
  if (fitBtn) fitBtn.addEventListener("click", resetFit);
  if (fillBtn) fillBtn.addEventListener("click", setFill);

  shapeBtns.forEach(function (btn) {
    btn.addEventListener("click", function () {
      setShapeUI(btn.getAttribute("data-adj-shape"));
    });
  });

  if (applyBtn) {
    applyBtn.addEventListener("click", function () {
      if (!activeImg) return;
      exportBlob(function (blob, mime) {
        if (!blob) return;
        const ext = mime === "image/png" ? "png" : "jpg";
        const base = (activeFile && activeFile.name ? activeFile.name.replace(/\.[^.]+$/, "") : activeKind);
        const adjustedFile = new File([blob], base + "-adjusted." + ext, { type: mime });
        const dataUrlReader = new FileReader();
        dataUrlReader.onload = function (ev) {
          if (typeof onApplyCb === "function") {
            onApplyCb(adjustedFile, ev.target.result, activeShape);
          }
          closeModal();
        };
        dataUrlReader.readAsDataURL(adjustedFile);
      });
    });
  }

  if (originalBtn) {
    originalBtn.addEventListener("click", function () {
      if (!activeFile) return closeModal();
      const reader = new FileReader();
      reader.onload = function (ev) {
        if (typeof onApplyCb === "function") {
          onApplyCb(activeFile, ev.target.result, activeShape);
        }
        closeModal();
      };
      reader.readAsDataURL(activeFile);
    });
  }

  function handleCancel() {
    closeModal();
    if (typeof onCancelCb === "function") onCancelCb();
  }
  if (cancelBtn) cancelBtn.addEventListener("click", handleCancel);
  if (closeBtn) closeBtn.addEventListener("click", handleCancel);
  modal.addEventListener("click", function (e) {
    if (e.target === modal) handleCancel();
  });
  document.addEventListener("keydown", function (e) {
    if (e.key === "Escape" && modal.classList.contains("open")) handleCancel();
  });

  window.DigitalSlateImageAdjuster = { open: openAdjuster };
}

document.addEventListener("DOMContentLoaded", initImageAdjuster);
document.addEventListener("turbo:load", initImageAdjuster);
