// Configure your import map in config/importmap.rb. Read more: https://github.com/rails/importmap-rails
import "@hotwired/turbo-rails"
import "controllers"
import "theme_library"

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
    const inTagline = document.getElementById("visiting_card_tagline");
    const inPhone = document.getElementById("visiting_card_phone");
    const inWa = document.getElementById("visiting_card_whatsapp");
    const inEmail = document.getElementById("visiting_card_email");
    const inAddress = document.getElementById("visiting_card_address");
    const inMaps = document.getElementById("visiting_card_maps_url");
    const inPrimary = document.getElementById("visiting_card_primary_color");
    const inAccent = document.getElementById("visiting_card_accent_color");
    const inPreset = document.getElementById("visiting_card_theme_preset");
    const logoInput = document.getElementById("visiting_card_logo");
    const specOutput = document.getElementById("spec-output");
    const avatarEl = document.getElementById("ed-avatar");
    const existingLogoSrc = avatarEl ? avatarEl.dataset.logoSrc : "";
    let uploadedLogoUrl = null;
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

    function getInitials(name) {
      return (name || "").trim().split(/\s+/).slice(0, 2).map(function (w) {
        return w ? w[0] : "";
      }).join("").toUpperCase() || "DS";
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
      return "DigitalSlate #01 Visiting Card Spec (₹20/mo)\nTheme: " + themeLabel + " (" + themeId + ")\nLogo Shape: " + shapeLabel + "\nFeatures: " + enabled.join(", ") + "\nColors: Primary " + p + ", Accent " + a;
    }

    function updatePreview() {
      const name = (inName && inName.value.trim()) || "Business Name";
      const tagline = (inTagline && inTagline.value) || "";
      const phone = (inPhone && inPhone.value) || "";
      const wa = (inWa && inWa.value) || "";
      const email = (inEmail && inEmail.value) || "";
      const address = (inAddress && inAddress.value) || "";
      const maps = (inMaps && inMaps.value) || "";

      const nameEl = document.getElementById("ed-name");
      const tagEl = document.getElementById("ed-tagline");
      const addrEl = document.getElementById("ed-address");
      const callBtn = document.getElementById("ed-btn-call");
      const waBtn = document.getElementById("ed-btn-wa");
      const emailBtn = document.getElementById("ed-block-email");
      const mapsBtn = document.getElementById("ed-block-maps");

      if (nameEl) nameEl.textContent = name;
      if (tagEl) tagEl.textContent = tagline;
      if (addrEl) {
        addrEl.textContent = address;
        addrEl.classList.toggle("hidden", address.trim() === "");
      }
      if (callBtn) callBtn.href = "tel:" + phone.replace(/\s+/g, "");
      if (waBtn) waBtn.href = "https://wa.me/" + wa.replace(/\D/g, "");
      if (emailBtn) emailBtn.href = "mailto:" + email;
      if (mapsBtn) mapsBtn.href = safeHttpUrl(maps);

      const useLogo = flagChecked("logo");
      const logoSrc = uploadedLogoUrl || existingLogoSrc;
      if (avatarEl) {
        if (useLogo && logoSrc) {
          avatarEl.classList.add("has-logo");
          avatarEl.textContent = "";
          const img = document.createElement("img");
          img.src = logoSrc;
          img.alt = "Shop Logo";
          avatarEl.appendChild(img);
        } else {
          avatarEl.classList.remove("has-logo");
          avatarEl.textContent = getInitials(name);
        }
      }

      const toggles = [
        ["logo-controls", flagChecked("logo")],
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
        const reader = new FileReader();
        reader.onload = function (ev) {
          uploadedLogoUrl = ev.target.result;
          updatePreview();
          showToast("Logo ready — click Save Card to keep it.");
        };
        reader.readAsDataURL(file);
      });
    }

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
        if (frame && cssCls) {
          frame.className = "preview-frame " + cssCls;
          applyLogoShape(frame, selectedLogoShape());
          frame.style.setProperty("--card-secondary", s);
          frame.setAttribute("data-theme-id", presetId);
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
}

document.addEventListener("DOMContentLoaded", initDigitalSlate);
document.addEventListener("turbo:load", initDigitalSlate);
