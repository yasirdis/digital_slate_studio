// DigitalSlate Theme Library — Search, Filter, Lazy Animations, 3D Tilt, Flip & Preview Modal
// Zero inline onclick handlers; safely bound on DOMContentLoaded and turbo:load.

function initThemeLibrary() {
  const prefersReducedMotion = window.matchMedia && window.matchMedia("(prefers-reduced-motion: reduce)").matches;

  // 1. Lazy animation activation (pause off-screen animated themes for 60fps mobile scrolling)
  const lazyCards = document.querySelectorAll("[data-theme-lazy]");
  if (lazyCards.length > 0 && "IntersectionObserver" in window) {
    const observer = new IntersectionObserver(function (entries) {
      entries.forEach(function (entry) {
        entry.target.classList.toggle("is-visible", entry.isIntersecting);
      });
    }, { rootMargin: "120px 0px" });

    lazyCards.forEach(function (card) {
      if (!card.dataset.vcObserved) {
        card.dataset.vcObserved = "true";
        observer.observe(card);
      }
    });
  } else {
    lazyCards.forEach(function (card) { card.classList.add("is-visible"); });
  }

  // 2. Interactive 3D Pointer Tilt & Specular Glare
  if (!prefersReducedMotion) {
    document.querySelectorAll("[data-vc-tilt]").forEach(function (el) {
      if (el.dataset.vcTiltBound) return;
      el.dataset.vcTiltBound = "true";

      el.addEventListener("pointermove", function (e) {
        if (e.pointerType === "touch") return;
        const rect = el.getBoundingClientRect();
        if (!rect.width || !rect.height) return;
        const px = (e.clientX - rect.left) / rect.width;
        const py = (e.clientY - rect.top) / rect.height;
        const rx = (0.5 - py) * 14;
        const ry = (px - 0.5) * 14;
        el.classList.add("vc-tilt-active");
        el.style.setProperty("--vc-tilt-x", rx.toFixed(2) + "deg");
        el.style.setProperty("--vc-tilt-y", ry.toFixed(2) + "deg");
        el.style.setProperty("--vc-glare-x", (px * 100).toFixed(1) + "%");
        el.style.setProperty("--vc-glare-y", (py * 100).toFixed(1) + "%");
      });

      el.addEventListener("pointerleave", function () {
        el.style.setProperty("--vc-tilt-x", "0deg");
        el.style.setProperty("--vc-tilt-y", "0deg");
        el.classList.remove("vc-tilt-active");
      });
    });
  }

  // 3. Interactive 3D Flip Card Toggle
  document.querySelectorAll("[data-vc-flip-trigger]").forEach(function (trigger) {
    if (trigger.dataset.vcFlipBound) return;
    trigger.dataset.vcFlipBound = "true";
    trigger.addEventListener("click", function (e) {
      e.stopPropagation();
      const targetId = trigger.getAttribute("data-vc-flip-trigger");
      const frame = targetId ? document.getElementById(targetId) : trigger.closest(".vc-layout-flip_3d");
      if (frame) frame.classList.toggle("is-flipped");
    });
  });

  // 4. Theme Picker Gallery Controller
  const root = document.getElementById("theme-library-root");
  if (!root || root.dataset.vcLibraryBound) return;
  root.dataset.vcLibraryBound = "true";

  const catalogEl = document.getElementById("tg-theme-catalog-data");
  let catalog = [];
  try {
    catalog = catalogEl ? JSON.parse(catalogEl.getAttribute("data-catalog") || "[]") : [];
  } catch (e) {
    catalog = [];
  }
  const byId = {};
  catalog.forEach(function (t) { byId[t.id] = t; });

  const searchInput = document.getElementById("tg-search-input");
  const searchClear = document.getElementById("tg-search-clear");
  const resultCount = document.getElementById("tg-result-count");
  const emptyState = document.getElementById("tg-empty-state");
  const resetBtn = document.getElementById("tg-reset-filters");
  const catButtons = document.querySelectorAll("[data-category-filter]");
  const cardEls = Array.from(document.querySelectorAll("[data-theme-card]"));
  const stickySwatch = document.getElementById("tg-sticky-swatch");
  const stickyName = document.getElementById("tg-sticky-name");
  const stickyPreviewBtn = document.getElementById("tg-sticky-preview-btn");
  const continueBtn = document.getElementById("tg-continue-btn");
  const useThemeLink = document.getElementById("tg-use-theme-link");
  const applyEditLink = document.getElementById("tg-apply-edit-link");

  // Modal elements
  const modal = document.getElementById("tg-preview-modal");
  const modalClose = document.getElementById("tg-modal-close");
  const modalFrame = document.getElementById("tg-modal-frame");
  const modalStd = document.getElementById("tg-modal-standard-view");
  const modalFlip = document.getElementById("tg-modal-flip-view");
  const modalChip = document.getElementById("tg-modal-chip");
  const modalChipText = document.getElementById("tg-modal-chip-text");
  const modalFlipChipText = document.getElementById("tg-modal-flip-chip-text");
  const modalBarcode = document.getElementById("tg-modal-barcode");
  const modalCat = document.getElementById("tg-modal-cat");
  const modalTitle = document.getElementById("tg-modal-title");
  const modalDesc = document.getElementById("tg-modal-desc");
  const specLayout = document.getElementById("tg-spec-layout");
  const specEffect = document.getElementById("tg-spec-effect");
  const specSurface = document.getElementById("tg-spec-surface");
  const specFont = document.getElementById("tg-spec-font");
  const modalSelectBtn = document.getElementById("tg-modal-select-btn");
  const modalPrevBtn = document.getElementById("tg-modal-prev");
  const modalNextBtn = document.getElementById("tg-modal-next");

  // Studio Flow Integration (Step 1 Theme Selection <-> Step 2 4-Tab Form)
  const stepThemes = document.getElementById("creation-step-themes");
  const stepForm = document.getElementById("creation-step-form");
  const openThemePickerBtn = document.getElementById("open-theme-picker-btn");

  let activeCategory = "all";
  let selectedId = root.getAttribute("data-selected-theme") || "slate";
  let modalThemeId = selectedId;

  function prettyLabel(val) {
    return (val || "").replace(/_/g, " ");
  }

  function filteredIds() {
    return cardEls.filter(function (el) {
      return !el.classList.contains("hidden");
    }).map(function (el) {
      return el.getAttribute("data-theme-card");
    });
  }

  function applyFilters() {
    const query = searchInput ? searchInput.value.trim().toLowerCase() : "";
    const terms = query ? query.split(/\s+/) : [];
    let visible = 0;

    cardEls.forEach(function (card) {
      const cat = card.getAttribute("data-category");
      const hay = card.getAttribute("data-search") || "";
      const catMatch = (activeCategory === "all") || (cat === activeCategory);
      const qMatch = terms.every(function (term) { return hay.includes(term); });
      const show = catMatch && qMatch;
      card.classList.toggle("hidden", !show);
      if (show) visible += 1;
    });

    if (searchClear) searchClear.classList.toggle("visible", query.length > 0);
    if (resultCount) resultCount.textContent = "Showing " + visible + " of " + cardEls.length + " themes";
    if (emptyState) emptyState.classList.toggle("hidden", visible > 0);
  }

  function syncThemeIntoStudio(theme) {
    if (!theme) return;
    const inPreset = document.getElementById("visiting_card_theme_preset");
    const inPrimary = document.getElementById("visiting_card_primary_color");
    const inAccent = document.getElementById("visiting_card_accent_color");
    const edFrame = document.getElementById("ed-preview-card");
    const summarySwatch = document.getElementById("studio-theme-swatch");
    const summaryName = document.getElementById("studio-theme-name");
    const summaryCat = document.getElementById("studio-theme-cat");
    const chipText = document.getElementById("ed-theme-chip-text");

    if (inPreset) inPreset.value = theme.id;
    if (inPrimary) inPrimary.value = theme.primary;
    if (inAccent) inAccent.value = theme.accent;
    if (summarySwatch) summarySwatch.style.background = "linear-gradient(135deg, " + theme.primary + ", " + theme.accent + ")";
    if (summaryName) summaryName.textContent = theme.name;
    if (summaryCat) summaryCat.textContent = theme.categoryLabel;
    if (chipText) chipText.textContent = theme.badge || "";

    if (edFrame) {
      const checkedShape = document.querySelector('input[name="visiting_card[logo_shape]"]:checked');
      const currentShape = checkedShape ? checkedShape.value : (edFrame.getAttribute("data-logo-shape") || "circle");
      const safeShape = ["circle", "square", "rectangle"].includes(currentShape) ? currentShape : "circle";
      edFrame.className = "preview-frame " + theme.cssClasses + " vc-logo-shape-" + safeShape;
      edFrame.setAttribute("data-logo-shape", safeShape);
      edFrame.setAttribute("data-theme-id", theme.id);
      edFrame.setAttribute("data-theme-effect", theme.effect);
      edFrame.setAttribute("data-theme-layout", theme.layout);
      edFrame.style.setProperty("--card-primary", theme.primary);
      edFrame.style.setProperty("--card-accent", theme.accent);
      edFrame.style.setProperty("--card-secondary", theme.secondary);
    }

    // Trigger existing studio preview sync if input listeners exist
    if (inPreset) inPreset.dispatchEvent(new Event("change", { bubbles: true }));
  }

  function selectTheme(id, notify) {
    const theme = byId[id];
    if (!theme) return;
    selectedId = id;
    root.setAttribute("data-selected-theme", id);

    cardEls.forEach(function (card) {
      const cid = card.getAttribute("data-theme-card");
      const active = (cid === id);
      card.classList.toggle("selected", active);
      const btn = card.querySelector("[data-select-theme]");
      if (btn) {
        btn.classList.toggle("ds-btn-primary", active);
        btn.textContent = active ? "✓ Selected" : "Select";
      }
    });

    if (stickySwatch) stickySwatch.style.background = "linear-gradient(135deg, " + theme.primary + ", " + theme.accent + ")";
    if (stickyName) stickyName.textContent = theme.name;

    if (useThemeLink && useThemeLink.dataset.loggedIn === "true") {
      useThemeLink.href = useThemeLink.dataset.baseUrl + "?theme=" + encodeURIComponent(id);
    }
    if (applyEditLink) {
      applyEditLink.href = applyEditLink.dataset.baseUrl + "?theme=" + encodeURIComponent(id);
    }

    syncThemeIntoStudio(theme);

    if (notify) {
      const toastMsg = document.getElementById("ds-toast-msg");
      const toastEl = document.getElementById("ds-toast");
      if (toastMsg && toastEl) {
        toastMsg.textContent = "Selected: " + theme.name;
        toastEl.classList.add("show");
        setTimeout(function () { toastEl.classList.remove("show"); }, 2000);
      }
    }
  }

  function openModal(id) {
    const theme = byId[id];
    if (!theme || !modal || !modalFrame) return;
    modalThemeId = id;

    modalFrame.className = "preview-frame " + theme.cssClasses;
    modalFrame.classList.remove("is-flipped");
    modalFrame.style.setProperty("--card-primary", theme.primary);
    modalFrame.style.setProperty("--card-accent", theme.accent);
    modalFrame.style.setProperty("--card-secondary", theme.secondary);

    const isFlip = theme.layout === "flip_3d";
    if (modalStd) modalStd.classList.toggle("hidden", isFlip);
    if (modalFlip) modalFlip.classList.toggle("hidden", !isFlip);
    if (modalBarcode) modalBarcode.classList.toggle("hidden", theme.layout !== "ticket_stub");

    if (modalChip) modalChip.classList.toggle("hidden", !theme.badge);
    if (modalChipText) modalChipText.textContent = theme.badge || "";
    if (modalFlipChipText) modalFlipChipText.textContent = theme.badge || "3D FLIP";

    if (modalCat) modalCat.textContent = theme.categoryLabel;
    if (modalTitle) modalTitle.textContent = theme.name;
    if (modalDesc) modalDesc.textContent = theme.description;
    if (specLayout) specLayout.textContent = prettyLabel(theme.layout);
    if (specEffect) specEffect.textContent = prettyLabel(theme.effect);
    if (specSurface) specSurface.textContent = prettyLabel(theme.surface);
    if (specFont) specFont.textContent = prettyLabel(theme.font);

    if (modalSelectBtn) {
      modalSelectBtn.textContent = (id === selectedId) ? "✓ Currently Selected" : "Select This Theme";
    }

    modal.classList.add("open");
    document.body.style.overflow = "hidden";
  }

  function closeModal() {
    if (!modal) return;
    modal.classList.remove("open");
    document.body.style.overflow = "";
  }

  function stepModal(delta) {
    const list = filteredIds();
    if (!list.length) return;
    const idx = list.indexOf(modalThemeId);
    const nextIdx = (idx === -1) ? 0 : (idx + delta + list.length) % list.length;
    openModal(list[nextIdx]);
  }

  // Bind category pills
  catButtons.forEach(function (btn) {
    btn.addEventListener("click", function () {
      activeCategory = btn.getAttribute("data-category-filter") || "all";
      catButtons.forEach(function (b) {
        const isAct = (b === btn);
        b.classList.toggle("active", isAct);
        b.setAttribute("aria-selected", isAct ? "true" : "false");
      });
      applyFilters();
    });
  });

  if (searchInput) searchInput.addEventListener("input", applyFilters);
  if (searchClear) {
    searchClear.addEventListener("click", function () {
      if (searchInput) searchInput.value = "";
      applyFilters();
      if (searchInput) searchInput.focus();
    });
  }
  if (resetBtn) {
    resetBtn.addEventListener("click", function () {
      if (searchInput) searchInput.value = "";
      activeCategory = "all";
      catButtons.forEach(function (b) {
        const isAll = (b.getAttribute("data-category-filter") === "all");
        b.classList.toggle("active", isAll);
        b.setAttribute("aria-selected", isAll ? "true" : "false");
      });
      applyFilters();
    });
  }

  // Bind Select & Preview buttons via delegation
  root.addEventListener("click", function (e) {
    const selectBtn = e.target.closest("[data-select-theme]");
    if (selectBtn) {
      e.stopPropagation();
      selectTheme(selectBtn.getAttribute("data-select-theme"), true);
      return;
    }

    const previewTrigger = e.target.closest("[data-preview-theme]");
    if (previewTrigger) {
      openModal(previewTrigger.getAttribute("data-preview-theme"));
    }
  });

  if (stickyPreviewBtn) {
    stickyPreviewBtn.addEventListener("click", function () {
      openModal(selectedId);
    });
  }

  // Modal controls
  if (modalClose) modalClose.addEventListener("click", closeModal);
  if (modal) {
    modal.addEventListener("click", function (e) {
      if (e.target === modal) closeModal();
    });
  }
  if (modalPrevBtn) modalPrevBtn.addEventListener("click", function () { stepModal(-1); });
  if (modalNextBtn) modalNextBtn.addEventListener("click", function () { stepModal(1); });
  if (modalSelectBtn) {
    modalSelectBtn.addEventListener("click", function () {
      selectTheme(modalThemeId, true);
      closeModal();
    });
  }

  document.addEventListener("keydown", function (e) {
    if (!modal || !modal.classList.contains("open")) return;
    if (e.key === "Escape") closeModal();
    if (e.key === "ArrowLeft") stepModal(-1);
    if (e.key === "ArrowRight") stepModal(1);
  });

  // Step 1 -> Step 2 (Continue to existing Card Form)
  if (continueBtn && stepThemes && stepForm) {
    continueBtn.addEventListener("click", function () {
      const theme = byId[selectedId];
      const edFrame = document.getElementById("ed-preview-card");
      const currentIsFlip = edFrame && edFrame.getAttribute("data-theme-layout") === "flip_3d";
      const nextIsFlip = theme && theme.layout === "flip_3d";

      // If crossing into/out of a 3D flip layout, load the server-rendered flip DOM cleanly.
      if (currentIsFlip !== nextIsFlip) {
        window.location.href = "/visiting_cards/new?theme=" + encodeURIComponent(selectedId) + "&step=form";
        return;
      }

      syncThemeIntoStudio(theme);
      stepThemes.classList.add("hidden");
      stepForm.classList.remove("hidden");
      window.scrollTo({ top: 0, behavior: prefersReducedMotion ? "auto" : "smooth" });
    });
  }

  // Step 2 -> Step 1 (Change Theme before submitting)
  function reopenPicker() {
    if (!stepThemes || !stepForm) return;
    stepForm.classList.add("hidden");
    stepThemes.classList.remove("hidden");
    window.scrollTo({ top: 0, behavior: prefersReducedMotion ? "auto" : "smooth" });
  }
  if (openThemePickerBtn) openThemePickerBtn.addEventListener("click", reopenPicker);
  const tabBrowseThemesBtn = document.getElementById("tab-browse-themes-btn");
  if (tabBrowseThemesBtn) tabBrowseThemesBtn.addEventListener("click", reopenPicker);

  // Sync initial selected theme colors if arriving directly with ?theme=...
  selectTheme(selectedId, false);
}

document.addEventListener("DOMContentLoaded", initThemeLibrary);
document.addEventListener("turbo:load", initThemeLibrary);
