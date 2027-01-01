// Configure your import map in config/importmap.rb. Read more: https://github.com/rails/importmap-rails
import "@hotwired/turbo-rails"
import "controllers"
import "theme_library"
import "social_and_details"
import "image_adjuster"
import "landing_motion"
import "vc_cinema"
import "royal_king_reveal"
import "catalog_studio"
import "catalog_3d_motion"
import "catalog_art_fx"
import "studio_split"
import "catalog_image_adjuster"

// DigitalSlate minimal vanilla JS — no inline onclick handlers.
function initDigitalSlate() {
  const toastEl = document.getElementById("ds-toast");
  const toastMsg = document.getElementById("ds-toast-msg");
  let toastTimer = null;

  function showToast(msg) {
    if (!toastEl || !toastMsg) return;
    toastMsg.textContent = msg;
    toastEl.classList.add("show");
    clearTimeout(toastTimer);
    toastTimer = setTimeout(function () {
      toastEl.classList.remove("show");
    }, 2600);
  }

  function copyToClipboard(text) {
    if (navigator.clipboard && typeof navigator.clipboard.writeText === "function") {
      navigator.clipboard.writeText(text).then(function () {
        showToast("Copied to clipboard!");
      }).catch(function () {
        fallbackCopy(text);
      });
    } else {
      fallbackCopy(text);
    }
  }

  function fallbackCopy(text) {
    const ta = document.createElement("textarea");
    ta.value = text;
    ta.setAttribute("readonly", "");
    ta.style.position = "fixed";
    ta.style.left = "-9999px";
    document.body.appendChild(ta);
    ta.select();
    try {
      document.execCommand("copy");
      showToast("Copied to clipboard!");
    } catch (e) {
      showToast("Please copy the text manually.");
    }
    document.body.removeChild(ta);
  }

  // Editor Tab Switching (Locked 4-Tab Panel)
  document.querySelectorAll(".tab-btn").forEach(function (btn) {
    if (btn.dataset.dsBound) return;
    btn.dataset.dsBound = "true";
    btn.addEventListener("click", function () {
      const tabId = btn.getAttribute("data-tab");
      const pane = document.getElementById(tabId);
      if (!pane) return;
      document.querySelectorAll(".tab-btn").forEach(function (b) { b.classList.remove("active"); });
      document.querySelectorAll(".tab-content").forEach(function (c) { c.classList.remove("active"); });
      btn.classList.add("active");
      pane.classList.add("active");
    });
  });

  // Mobile View / Desktop View Toggle
  document.querySelectorAll(".preview-toggle-btn").forEach(function (btn) {
    if (btn.dataset.dsBound) return;
    btn.dataset.dsBound = "true";
    btn.addEventListener("click", function () {
      const mode = btn.getAttribute("data-mode");
      const isDesktop = mode === "desktop";
      const targetId = btn.getAttribute("data-target");
      const target = targetId ? document.getElementById(targetId) : document.querySelector("[data-preview-container]");
      if (target) target.classList.toggle("desktop-mode", isDesktop);

      document.querySelectorAll(".preview-toggle-btn").forEach(function (b) {
        b.classList.toggle("active", b.getAttribute("data-mode") === mode);
      });
    });
  });

  // QR Drawer Toggle
  document.querySelectorAll("[data-qr-toggle]").forEach(function (btn) {
    if (btn.dataset.dsBound) return;
    btn.dataset.dsBound = "true";
    btn.addEventListener("click", function () {
      const drawerId = btn.getAttribute("data-qr-toggle");
      const drawer = document.getElementById(drawerId);
      if (drawer) drawer.classList.toggle("open");
    });
  });

  // Payment Radio Card Selection
  document.querySelectorAll(".radio-card").forEach(function (label) {
    if (label.dataset.dsBound) return;
    label.dataset.dsBound = "true";
    label.addEventListener("click", function () {
      document.querySelectorAll(".radio-card").forEach(function (r) { r.classList.remove("selected"); });
      label.classList.add("selected");
      const radio = label.querySelector('input[type="radio"]');
      if (radio) radio.checked = true;
    });
  });

  // Live Studio Preview Sync
  const studio = document.getElementById("card-studio-form");
  if (studio && !studio.dataset.dsBound) {
    studio.dataset.dsBound = "true";

    const inName = document.getElementById("visiting_card_business_name");
    const inFullName = document.getElementById("visiting_card_full_name");
    const inTagline = document.getElementById("visiting_card_tagline");
    const inPhone = document.getElementById("visiting_card_phone");
    const inWa = document.getElementById("visiting_card_whatsapp");
    const inEmail = document.getElementById("visiting_card_email");
    const inAddress = document.getElementById("visiting_card_address");
    const inMaps = document.getElementById("visiting_card_maps_url");
    const inPrimary = document.getElementById("visiting_card_primary_color");
    const inAccent = document.getElementById("visiting_card_accent_color");
    const inPreset = document.getElementById("visiting_card_theme_preset");
    const inAvatarId = document.getElementById("visiting_card_selected_avatar_id");
    const logoInput = document.getElementById("visiting_card_logo");
    const profileInput = document.getElementById("visiting_card_profile_picture");
    const specOutput = document.getElementById("spec-output");
    const avatarEl = document.getElementById("ed-avatar");
    const profileEl = document.getElementById("ed-profile-avatar");
    const identityWrap = document.getElementById("ed-identity-media");
    const existingLogoSrc = avatarEl ? avatarEl.dataset.logoSrc : "";
    const existingProfileSrc = profileEl ? profileEl.dataset.profileSrc : "";
    let uploadedLogoUrl = null;
    let uploadedProfileUrl = null;
    let selectedAvatarUrl = profileEl ? (profileEl.dataset.avatarUrl || "") : "";
    const hexPattern = /^#[0-9A-Fa-f]{6}$/;

    function safeHex(val, fallback) {
      return hexPattern.test(val || "") ? val.toUpperCase() : fallback;
    }

    function safeHttpUrl(val) {
      if (!val) return "#";
      try {
        const parsed = new URL(val);
        if (parsed.protocol === "http:" || parsed.protocol === "https:") return parsed.href;
      } catch (e) {
        return "#";
      }
      return "#";
    }

    function getInitials(text) {
      const words = (text || "").trim().split(/[\s\-_]+/).filter(Boolean);
      const letters = words.map(function (w) {
        const m = w.match(/[A-Za-z0-9]/);
        return m ? m[0] : "";
      }).join("").toUpperCase().slice(0, 4);
      return letters || "DS";
    }

    function selectedCardType() {
      const checked = studio.querySelector('input[name="visiting_card[card_type]"]:checked');
      return (checked && checked.value === "individual") ? "individual" : "business";
    }

    function selectedProfileMode() {
      const checked = studio.querySelector('input[name="visiting_card[profile_mode]"]:checked');
      const val = checked ? checked.value : "initials";
      return ["initials", "upload", "avatar"].includes(val) ? val : "initials";
    }

    function setInitialsContent(el, letters) {
      if (!el) return;
      el.setAttribute("data-initials-len", String(letters.length));
      el.textContent = "";
      const span = document.createElement("span");
      span.className = "ds-initials-text";
      span.textContent = letters;
      el.appendChild(span);
    }

    function flagChecked(key) {
      const cb = document.getElementById("flag_" + key);
      return cb ? cb.checked : true;
    }

    function selectedLogoShape() {
      const checked = studio.querySelector('input[name="visiting_card[logo_shape]"]:checked');
      const val = checked ? checked.value : "circle";
      return ["circle", "square", "rectangle"].includes(val) ? val : "circle";
    }

    function applyLogoShape(frameEl, shape) {
      if (!frameEl) return;
      const safeShape = ["circle", "square", "rectangle"].includes(shape) ? shape : "circle";
      frameEl.classList.remove("vc-logo-shape-circle", "vc-logo-shape-square", "vc-logo-shape-rectangle");
      frameEl.classList.add("vc-logo-shape-" + safeShape);
      frameEl.setAttribute("data-logo-shape", safeShape);
    }

    function buildSpecText() {
      const enabled = [];
      studio.querySelectorAll("[data-feature-label]").forEach(function (cb) {
        if (cb.checked) enabled.push(cb.getAttribute("data-feature-label"));
      });
      const p = safeHex(inPrimary ? inPrimary.value : "", "#0F172A");
      const a = safeHex(inAccent ? inAccent.value : "", "#2563EB");
      const themeId = (inPreset && inPreset.value) ? inPreset.value : "slate";
      const summaryName = document.getElementById("studio-theme-name");
      const themeLabel = summaryName ? summaryName.textContent.trim() : themeId;
      const shape = selectedLogoShape();
      const shapeLabel = shape.charAt(0).toUpperCase() + shape.slice(1);
      const cardTypeLabel = selectedCardType() === "individual" ? "Individual Card" : "Business Card";
      const modeMap = { initials: "Use Initials", upload: "Upload Custom Image", avatar: "Select Avatar" };
      const modeLabel = modeMap[selectedProfileMode()] || "Use Initials";
      return "DigitalSlate #01 Visiting Card Spec (₹20/mo)\nType: " + cardTypeLabel + "\nTheme: " + themeLabel + " (" + themeId + ")\nLogo Shape: " + shapeLabel + "\nProfile Mode: " + modeLabel + "\nFeatures: " + enabled.join(", ") + "\nColors: Primary " + p + ", Accent " + a;
    }

    function updatePreview() {
      const cardType = selectedCardType();
      const isIndividual = (cardType === "individual");
      const bizRaw = (inName && inName.value.trim()) || "";
      const fullRaw = (inFullName && inFullName.value.trim()) || "";
      const displayTitle = isIndividual ? (fullRaw || bizRaw || "Full Name") : (bizRaw || fullRaw || "Business Name");
      const bizInitials = getInitials(bizRaw || fullRaw);
      const personInitials = getInitials(fullRaw || bizRaw);
      const tagline = (inTagline && inTagline.value) || "";
      const phone = (inPhone && inPhone.value) || "";
      const wa = (inWa && inWa.value) || "";
      const email = (inEmail && inEmail.value) || "";
      const address = (inAddress && inAddress.value) || "";
      const maps = (inMaps && inMaps.value) || "";

      // Business name is required only for Business Cards
      if (inName) inName.required = !isIndividual;
      const bizLabel = document.getElementById("label-business-name");
      if (bizLabel) bizLabel.textContent = isIndividual ? "Company / Brand (Optional)" : "Business / Company Name";

      const hintBiz = document.getElementById("hint-biz-initials");
      const hintPerson = document.getElementById("hint-person-initials");
      if (hintBiz) hintBiz.textContent = bizInitials;
      if (hintPerson) hintPerson.textContent = personInitials;

      const nameEl = document.getElementById("ed-name");
      const repEl = document.getElementById("ed-rep-name");
      const tagEl = document.getElementById("ed-tagline");
      const addrEl = document.getElementById("ed-address");
      const callBtn = document.getElementById("ed-btn-call");
      const waBtn = document.getElementById("ed-btn-wa");
      const emailBtn = document.getElementById("ed-block-email");
      const mapsBtn = document.getElementById("ed-block-maps");

      if (nameEl) nameEl.textContent = displayTitle;
      if (repEl) {
        const showRep = !isIndividual && fullRaw !== "" && fullRaw.toLowerCase() !== bizRaw.toLowerCase();
        repEl.textContent = fullRaw;
        repEl.classList.toggle("hidden", !showRep);
      }
      if (tagEl) tagEl.textContent = tagline;
      if (addrEl) {
        addrEl.textContent = address;
        addrEl.classList.toggle("hidden", address.trim() === "");
      }
      if (callBtn) callBtn.href = "tel:" + phone.replace(/\s+/g, "");
      if (waBtn) waBtn.href = "https://wa.me/" + wa.replace(/\D/g, "");
      if (emailBtn) emailBtn.href = "mailto:" + email;
      if (mapsBtn) mapsBtn.href = safeHttpUrl(maps);

      // Logo frame state (Upload vs Business Initials vs Hidden)
      const useLogo = flagChecked("logo");
      const logoSrc = uploadedLogoUrl || existingLogoSrc;
      if (avatarEl) {
        avatarEl.classList.toggle("hidden", !useLogo);
        if (useLogo && logoSrc) {
          avatarEl.classList.add("has-logo");
          avatarEl.classList.remove("is-initials");
          avatarEl.textContent = "";
          const img = document.createElement("img");
          img.src = logoSrc;
          img.alt = "Business Logo";
          avatarEl.appendChild(img);
        } else {
          avatarEl.classList.remove("has-logo");
          avatarEl.classList.add("is-initials");
          setInitialsContent(avatarEl, bizInitials);
        }
      }

      // Profile picture / 2D-3D avatar / initials state
      const useProfile = flagChecked("profile_picture");
      const pMode = selectedProfileMode();
      const profileSrc = uploadedProfileUrl || existingProfileSrc;
      if (profileEl) {
        profileEl.classList.toggle("hidden", !useProfile);
        profileEl.classList.remove("has-photo", "has-avatar", "is-initials");
        if (useProfile && pMode === "upload" && profileSrc) {
          profileEl.classList.add("has-photo");
          profileEl.textContent = "";
          const img = document.createElement("img");
          img.src = profileSrc;
          img.alt = "Profile Photo";
          img.className = "ds-profile-photo-img";
          profileEl.appendChild(img);
        } else if (useProfile && pMode === "avatar" && selectedAvatarUrl) {
          profileEl.classList.add("has-avatar");
          profileEl.textContent = "";
          const img = document.createElement("img");
          img.src = selectedAvatarUrl;
          img.alt = "Selected Avatar";
          img.className = "ds-profile-avatar-img";
          profileEl.appendChild(img);
        } else {
          profileEl.classList.add("is-initials");
          setInitialsContent(profileEl, personInitials);
        }
      }

      // Identity wrapper paired/hidden state
      if (identityWrap) {
        identityWrap.classList.toggle("hidden", !useLogo && !useProfile);
        identityWrap.classList.toggle("is-paired", useLogo && useProfile);
      }

      // Toggle mode panels & active option highlights
      ["upload", "avatar", "initials"].forEach(function (m) {
        const panel = document.getElementById("profile-panel-" + m);
        if (panel) panel.classList.toggle("hidden", pMode !== m);
      });
      studio.querySelectorAll("[data-profile-mode-opt]").forEach(function (opt) {
        opt.classList.toggle("active", opt.getAttribute("data-profile-mode-opt") === pMode);
      });
      studio.querySelectorAll("[data-card-type-opt]").forEach(function (opt) {
        opt.classList.toggle("active", opt.getAttribute("data-card-type-opt") === cardType);
      });

      const toggles = [
        ["logo-controls", useLogo],
        ["profile-controls", useProfile],
        ["color-controls", flagChecked("colors")],
        ["ed-block-call", flagChecked("call")],
        ["ed-block-email", flagChecked("email")],
        ["ed-block-maps", flagChecked("maps")],
        ["ed-block-vcf", flagChecked("vcf")],
        ["ed-block-qr", flagChecked("qr")],
        ["ed-block-footer", flagChecked("footer")]
      ];
      toggles.forEach(function (pair) {
        const el = document.getElementById(pair[0]);
        if (el) el.classList.toggle("hidden", !pair[1]);
      });

      const primary = safeHex(inPrimary ? inPrimary.value : "", "#0F172A");
      const accent = safeHex(inAccent ? inAccent.value : "", "#2563EB");
      const frame = document.getElementById("ed-preview-card");
      const shape = selectedLogoShape();
      studio.querySelectorAll(".logo-shape-option").forEach(function (opt) {
        if (opt.hasAttribute("data-profile-mode-opt") || opt.hasAttribute("data-card-type-opt")) return;
        const radio = opt.querySelector('input[type="radio"]');
        opt.classList.toggle("active", Boolean(radio && radio.checked));
      });
      if (frame) {
        frame.style.setProperty("--card-primary", primary);
        frame.style.setProperty("--card-accent", accent);
        applyLogoShape(frame, shape);
      }

      if (specOutput) specOutput.value = buildSpecText();
    }

    studio.querySelectorAll("input, textarea").forEach(function (el) {
      el.addEventListener("input", updatePreview);
      el.addEventListener("change", updatePreview);
    });

    let lastLogoFile = null;
    let lastProfileFile = null;

    function assignFileToInput(inputEl, file) {
      if (!inputEl || !file || typeof DataTransfer === "undefined") return;
      try {
        const dt = new DataTransfer();
        dt.items.add(file);
        inputEl.files = dt.files;
      } catch (err) {
        // Gracefully keep preview even if browser blocks programmatic FileList assignment
      }
    }

    function openCropperFor(kind, file, inputEl) {
      if (!file) return;
      if (kind === "logo") lastLogoFile = file;
      if (kind === "profile") lastProfileFile = file;

      const applyAdjusted = function (finalFile, dataUrl, chosenShape) {
        assignFileToInput(inputEl, finalFile);
        if (kind === "logo") {
          uploadedLogoUrl = dataUrl;
          const logoFlag = document.getElementById("flag_logo");
          if (logoFlag) logoFlag.checked = true;
          if (chosenShape) {
            const shapeRadio = document.getElementById("logo_shape_" + chosenShape);
            if (shapeRadio) shapeRadio.checked = true;
          }
          const adjBtn = document.getElementById("adjust-logo-btn");
          if (adjBtn) adjBtn.classList.remove("hidden");
          updatePreview();
          showToast("Logo adjusted — click Save Card to keep it.");
        } else {
          uploadedProfileUrl = dataUrl;
          const profFlag = document.getElementById("flag_profile_picture");
          if (profFlag) profFlag.checked = true;
          const uploadRadio = document.getElementById("profile_mode_upload");
          if (uploadRadio) uploadRadio.checked = true;
          const adjBtn = document.getElementById("adjust-profile-btn");
          if (adjBtn) adjBtn.classList.remove("hidden");
          updatePreview();
          showToast("Profile photo adjusted — click Save Card to keep it.");
        }
      };

      if (window.DigitalSlateImageAdjuster && typeof window.DigitalSlateImageAdjuster.open === "function") {
        window.DigitalSlateImageAdjuster.open({
          kind: kind,
          file: file,
          shape: kind === "logo" ? selectedLogoShape() : "circle",
          onApply: applyAdjusted,
          onCancel: function () {
            if (inputEl && !((kind === "logo" && uploadedLogoUrl) || (kind === "profile" && uploadedProfileUrl))) {
              inputEl.value = "";
            }
          }
        });
      } else {
        const reader = new FileReader();
        reader.onload = function (ev) { applyAdjusted(file, ev.target.result, selectedLogoShape()); };
        reader.readAsDataURL(file);
      }
    }

    if (logoInput) {
      logoInput.addEventListener("change", function (e) {
        const file = e.target.files && e.target.files[0];
        if (!file) return;
        const allowed = ["image/png", "image/jpeg", "image/webp"];
        if (!allowed.includes(file.type)) {
          showToast("Only PNG, JPG, or WebP images are allowed.");
          logoInput.value = "";
          return;
        }
        if (file.size > 2 * 1024 * 1024) {
          showToast("Logo must be 2 MB or smaller.");
          logoInput.value = "";
          return;
        }
        openCropperFor("logo", file, logoInput);
      });
    }

    const adjustLogoBtn = document.getElementById("adjust-logo-btn");
    if (adjustLogoBtn) {
      adjustLogoBtn.addEventListener("click", function () {
        if (lastLogoFile) openCropperFor("logo", lastLogoFile, logoInput);
      });
    }

    if (profileInput) {
      profileInput.addEventListener("change", function (e) {
        const file = e.target.files && e.target.files[0];
        if (!file) return;
        const allowed = ["image/png", "image/jpeg", "image/webp"];
        if (!allowed.includes(file.type)) {
          showToast("Only PNG, JPG, or WebP images are allowed.");
          profileInput.value = "";
          return;
        }
        if (file.size > 2 * 1024 * 1024) {
          showToast("Profile picture must be 2 MB or smaller.");
          profileInput.value = "";
          return;
        }
        openCropperFor("profile", file, profileInput);
      });
    }

    const adjustProfileBtn = document.getElementById("adjust-profile-btn");
    if (adjustProfileBtn) {
      adjustProfileBtn.addEventListener("click", function () {
        if (lastProfileFile) openCropperFor("profile", lastProfileFile, profileInput);
      });
    }

    // Sensible defaults when switching Card Type on an unsaved card
    studio.querySelectorAll('input[name="visiting_card[card_type]"]').forEach(function (radio) {
      radio.addEventListener("change", function () {
        if (studio.action && studio.action.endsWith("/visiting_cards")) {
          const logoFlag = document.getElementById("flag_logo");
          const profFlag = document.getElementById("flag_profile_picture");
          if (radio.value === "individual") {
            if (logoFlag) logoFlag.checked = false;
            if (profFlag) profFlag.checked = true;
          } else {
            if (logoFlag) logoFlag.checked = true;
          }
        }
        updatePreview();
      });
    });

    // 2D & 3D Avatar Library Modal
    const avModal = document.getElementById("avatar-picker-modal");
    const avOpenBtn = document.getElementById("open-avatar-library-btn");
    const avCloseBtn = document.getElementById("av-modal-close");
    const avSearch = document.getElementById("av-search-input");
    const avEmpty = document.getElementById("av-empty-state");
    const avItems = Array.from(document.querySelectorAll(".av-item"));
    const avFilterBtns = document.querySelectorAll("[data-av-filter]");
    const avPrevImg = document.getElementById("av-preview-img");
    const avPrevDim = document.getElementById("av-preview-dim");
    const avPrevName = document.getElementById("av-preview-name");
    const avConfirmBtn = document.getElementById("av-confirm-btn");
    let avActiveFilter = "all";
    let pendingAvatar = avItems.find(function (el) { return el.classList.contains("selected"); }) || avItems[0] || null;

    function previewAvatarItem(item) {
      if (!item) return;
      pendingAvatar = item;
      avItems.forEach(function (el) { el.classList.toggle("selected", el === item); });
      if (avPrevImg) avPrevImg.src = item.getAttribute("data-avatar-url") || "";
      if (avPrevDim) avPrevDim.textContent = (item.getAttribute("data-avatar-dim") || "").toUpperCase() + " • " + (item.getAttribute("data-avatar-style") || "");
      if (avPrevName) avPrevName.textContent = item.getAttribute("data-avatar-name") || "";
    }

    function filterAvatars() {
      const q = avSearch ? avSearch.value.trim().toLowerCase() : "";
      const terms = q ? q.split(/\s+/) : [];
      let visible = 0;
      avItems.forEach(function (item) {
        const dim = item.getAttribute("data-avatar-dim");
        const cat = item.getAttribute("data-avatar-cat");
        const hay = item.getAttribute("data-avatar-search") || "";
        const catOk = (avActiveFilter === "all") || (avActiveFilter === dim) || (avActiveFilter === cat);
        const qOk = terms.every(function (t) { return hay.includes(t); });
        const show = catOk && qOk;
        item.classList.toggle("hidden", !show);
        if (show) visible += 1;
      });
      if (avEmpty) avEmpty.classList.toggle("hidden", visible > 0);
    }

    function closeAvModal() {
      if (!avModal) return;
      avModal.classList.remove("open");
      document.body.style.overflow = "";
    }

    if (avOpenBtn && avModal) {
      avOpenBtn.addEventListener("click", function () {
        avModal.classList.add("open");
        document.body.style.overflow = "hidden";
        if (pendingAvatar) previewAvatarItem(pendingAvatar);
      });
    }
    if (avCloseBtn) avCloseBtn.addEventListener("click", closeAvModal);
    if (avModal) {
      avModal.addEventListener("click", function (e) {
        if (e.target === avModal) closeAvModal();
      });
    }
    if (avSearch) avSearch.addEventListener("input", filterAvatars);
    avFilterBtns.forEach(function (btn) {
      btn.addEventListener("click", function () {
        avActiveFilter = btn.getAttribute("data-av-filter") || "all";
        avFilterBtns.forEach(function (b) { b.classList.toggle("active", b === btn); });
        filterAvatars();
      });
    });
    avItems.forEach(function (item) {
      item.addEventListener("click", function () { previewAvatarItem(item); });
    });
    if (avConfirmBtn) {
      avConfirmBtn.addEventListener("click", function () {
        if (!pendingAvatar) return;
        const id = pendingAvatar.getAttribute("data-avatar-id") || "";
        const url = pendingAvatar.getAttribute("data-avatar-url") || "";
        const name = pendingAvatar.getAttribute("data-avatar-name") || "";
        const meta = (pendingAvatar.getAttribute("data-avatar-dim") || "").toUpperCase() + " • " + (pendingAvatar.getAttribute("data-avatar-style") || "");
        if (inAvatarId) inAvatarId.value = id;
        selectedAvatarUrl = url;
        const thumb = document.getElementById("studio-avatar-preview");
        const ph = document.getElementById("studio-avatar-placeholder");
        const sName = document.getElementById("studio-avatar-name");
        const sMeta = document.getElementById("studio-avatar-meta");
        if (thumb) { thumb.src = url; thumb.classList.remove("hidden"); }
        if (ph) ph.classList.add("hidden");
        if (sName) sName.textContent = name;
        if (sMeta) sMeta.textContent = meta;
        const profFlag = document.getElementById("flag_profile_picture");
        if (profFlag) profFlag.checked = true;
        const avatarRadio = document.getElementById("profile_mode_avatar");
        if (avatarRadio) avatarRadio.checked = true;
        updatePreview();
        closeAvModal();
        showToast("Avatar selected: " + name);
      });
    }
    document.addEventListener("keydown", function (e) {
      if (e.key === "Escape" && avModal && avModal.classList.contains("open")) closeAvModal();
    });

    document.querySelectorAll(".theme-btn").forEach(function (btn) {
      btn.addEventListener("click", function () {
        document.querySelectorAll(".theme-btn").forEach(function (b) { b.classList.remove("active"); });
        btn.classList.add("active");
        const p = safeHex(btn.getAttribute("data-primary"), "#0F172A");
        const a = safeHex(btn.getAttribute("data-accent"), "#2563EB");
        const s = safeHex(btn.getAttribute("data-secondary"), "#0D9488");
        const presetId = btn.getAttribute("data-preset") || "slate";
        if (inPrimary) inPrimary.value = p;
        if (inAccent) inAccent.value = a;
        if (inPreset) inPreset.value = presetId;

        const frame = document.getElementById("ed-preview-card");
        const cssCls = btn.getAttribute("data-theme-classes");
        const nextLayout = btn.getAttribute("data-theme-layout") || "";
        const prevLayout = frame ? (frame.getAttribute("data-theme-layout") || "") : "";
        if (frame && cssCls) {
          frame.className = "preview-frame " + cssCls;
          applyLogoShape(frame, selectedLogoShape());
          frame.style.setProperty("--card-secondary", s);
          frame.setAttribute("data-theme-id", presetId);
          if (nextLayout) frame.setAttribute("data-theme-layout", nextLayout);
        }
        const summarySwatch = document.getElementById("studio-theme-swatch");
        const summaryName = document.getElementById("studio-theme-name");
        const summaryCat = document.getElementById("studio-theme-cat");
        if (summarySwatch) summarySwatch.style.background = "linear-gradient(135deg, " + p + ", " + a + ")";
        if (summaryName && btn.getAttribute("data-theme-name")) summaryName.textContent = btn.getAttribute("data-theme-name");
        if (summaryCat && btn.getAttribute("data-theme-cat")) summaryCat.textContent = btn.getAttribute("data-theme-cat");
        const chipText = document.getElementById("ed-theme-chip-text");
        if (chipText) chipText.textContent = btn.getAttribute("data-theme-badge") || "";
        updatePreview();
        if (nextLayout.startsWith("showcase_") || prevLayout.startsWith("showcase_")) {
          if (nextLayout !== prevLayout) {
            showToast("Theme selected — save card to load full 3D artwork.");
          }
        }
      });
    });

    const resetColorsBtn = document.getElementById("reset-colors");
    if (resetColorsBtn) {
      resetColorsBtn.addEventListener("click", function () {
        if (inPrimary) inPrimary.value = "#0F172A";
        if (inAccent) inAccent.value = "#2563EB";
        if (inPreset) inPreset.value = "slate";
        updatePreview();
        showToast("Colors reset to DigitalSlate default.");
      });
    }

    document.querySelectorAll("[data-copy-spec]").forEach(function (btn) {
      btn.addEventListener("click", function () {
        copyToClipboard(buildSpecText());
      });
    });

    updatePreview();
  }

  // Generic copy buttons (e.g. share link)
  document.querySelectorAll("[data-copy-text]").forEach(function (btn) {
    if (btn.dataset.dsBound) return;
    btn.dataset.dsBound = "true";
    btn.addEventListener("click", function () {
      copyToClipboard(btn.getAttribute("data-copy-text") || "");
    });
  });

  // Dashboard responsive sidebar drawer toggle (UI only)
  const dbShell = document.querySelector("[data-db-shell]");
  const dbToggle = document.querySelector("[data-db-sidebar-toggle]");
  if (dbShell && dbToggle && !dbToggle.dataset.dsBound) {
    dbToggle.dataset.dsBound = "true";
    const setDrawer = function (open) {
      dbShell.classList.toggle("is-sidebar-open", open);
      dbToggle.setAttribute("aria-expanded", open ? "true" : "false");
      document.body.style.overflow = open ? "hidden" : "";
    };
    dbToggle.addEventListener("click", function () {
      setDrawer(!dbShell.classList.contains("is-sidebar-open"));
    });
    dbShell.querySelectorAll("[data-db-sidebar-close]").forEach(function (closer) {
      closer.addEventListener("click", function () { setDrawer(false); });
    });
    if (!document.body.dataset.dbEscBound) {
      document.body.dataset.dbEscBound = "true";
      document.addEventListener("keydown", function (e) {
        const openShell = document.querySelector("[data-db-shell].is-sidebar-open");
        if (e.key === "Escape" && openShell) {
          openShell.classList.remove("is-sidebar-open");
          document.body.style.overflow = "";
          const tgl = document.querySelector("[data-db-sidebar-toggle]");
          if (tgl) tgl.setAttribute("aria-expanded", "false");
        }
      });
      document.addEventListener("turbo:before-cache", function () {
        const openShell = document.querySelector("[data-db-shell].is-sidebar-open");
        if (openShell) openShell.classList.remove("is-sidebar-open");
        document.body.style.overflow = "";
      });
    }
  }
}

document.addEventListener("DOMContentLoaded", initDigitalSlate);
document.addEventListener("turbo:load", initDigitalSlate);
