// DigitalSlate — Product & Service Catalog Studio + Public Interactivity
// Pure vanilla JS, zero inline onclick handlers, safe DOM updates (textContent only).

function initCatalogModule() {
  // 1. Studio Tabs
  document.querySelectorAll("[data-cat-tab]").forEach(function (btn) {
    if (btn.dataset.catBound) return;
    btn.dataset.catBound = "true";
    btn.addEventListener("click", function () {
      const tabKey = btn.getAttribute("data-cat-tab");
      const scope = btn.closest("[data-cat-studio]") || document;
      scope.querySelectorAll("[data-cat-tab]").forEach(function (b) {
        const active = b.getAttribute("data-cat-tab") === tabKey;
        b.classList.toggle("active", active);
        b.setAttribute("aria-selected", active ? "true" : "false");
      });
      scope.querySelectorAll("[data-cat-panel]").forEach(function (p) {
        p.classList.toggle("active", p.getAttribute("data-cat-panel") === tabKey);
      });
      const activeInput = document.getElementById("catalog_active_tab");
      if (activeInput) activeInput.value = tabKey;
    });
  });

  // 2. Preview viewport toggle (Mobile / Desktop)
  document.querySelectorAll("[data-cat-viewport]").forEach(function (btn) {
    if (btn.dataset.catBound) return;
    btn.dataset.catBound = "true";
    btn.addEventListener("click", function () {
      const mode = btn.getAttribute("data-cat-viewport");
      const targetId = btn.getAttribute("data-target") || "cat-preview-stage";
      const stage = document.getElementById(targetId);
      if (stage) {
        stage.classList.toggle("is-mobile", mode === "mobile");
        stage.classList.toggle("is-desktop", mode === "desktop");
      }
      const group = btn.parentElement || document;
      group.querySelectorAll("[data-cat-viewport]").forEach(function (b) {
        b.classList.toggle("active", b.getAttribute("data-cat-viewport") === mode);
      });
    });
  });

  // 3. Public / Detail Gallery thumbnail switcher
  document.querySelectorAll("[data-cat-thumb]").forEach(function (btn) {
    if (btn.dataset.catBound) return;
    btn.dataset.catBound = "true";
    btn.addEventListener("click", function () {
      const src = btn.getAttribute("data-cat-thumb");
      const mainId = btn.getAttribute("data-target") || "cat-detail-main-img";
      const main = document.getElementById(mainId);
      if (main && src) main.src = src;
      const strip = btn.closest(".cat-thumb-strip") || document;
      strip.querySelectorAll("[data-cat-thumb]").forEach(function (b) { b.classList.remove("active"); });
      btn.classList.add("active");
    });
  });

  // 4. Category filter chips on public catalog
  document.querySelectorAll("[data-cat-filter-btn]").forEach(function (btn) {
    if (btn.dataset.catBound) return;
    btn.dataset.catBound = "true";
    btn.addEventListener("click", function () {
      const group = btn.getAttribute("data-cat-filter-group");
      const val = btn.getAttribute("data-cat-filter-btn");
      const scope = btn.closest("[data-cat-root]") || document;
      scope.querySelectorAll('[data-cat-filter-btn][data-cat-filter-group="' + group + '"]').forEach(function (b) {
        b.classList.toggle("active", b === btn);
      });
      scope.querySelectorAll('[data-cat-item-group="' + group + '"]').forEach(function (card) {
        const cardCat = (card.getAttribute("data-cat-category") || "").toLowerCase();
        const show = val === "__all__" || cardCat === val.toLowerCase();
        card.classList.toggle("hidden", !show);
      });
    });
  });

  // 5. Inline Quick-View Modal for items without dedicated detail pages
  const modal = document.getElementById("cat-quickview-modal");
  if (modal && !modal.dataset.catBound) {
    modal.dataset.catBound = "true";
    const closeModal = function () {
      modal.classList.remove("open");
      modal.setAttribute("aria-hidden", "true");
      document.body.style.overflow = "";
    };
    modal.querySelectorAll("[data-cat-modal-close]").forEach(function (btn) {
      btn.addEventListener("click", closeModal);
    });
    modal.addEventListener("click", function (e) {
      if (e.target === modal) closeModal();
    });
    document.addEventListener("keydown", function (e) {
      if (e.key === "Escape" && modal.classList.contains("open")) closeModal();
    });
  }

  document.querySelectorAll("[data-cat-quickview]").forEach(function (trigger) {
    if (trigger.dataset.catBound) return;
    trigger.dataset.catBound = "true";
    trigger.addEventListener("click", function () {
      if (!modal) return;
      const payloadRaw = trigger.getAttribute("data-cat-quickview");
      if (!payloadRaw) return;
      let data = {};
      try {
        data = JSON.parse(payloadRaw);
      } catch (e) {
        return;
      }

      const titleEl = modal.querySelector("[data-qv-title]");
      const imgEl = modal.querySelector("[data-qv-img]");
      const imgWrap = modal.querySelector("[data-qv-img-wrap]");
      const catEl = modal.querySelector("[data-qv-category]");
      const priceEl = modal.querySelector("[data-qv-price]");
      const descEl = modal.querySelector("[data-qv-desc]");
      const specsWrap = modal.querySelector("[data-qv-specs]");
      const featsWrap = modal.querySelector("[data-qv-features]");
      const infoEl = modal.querySelector("[data-qv-additional]");
      const waBtn = modal.querySelector("[data-qv-wa]");

      if (titleEl) titleEl.textContent = data.name || "";
      if (imgWrap && imgEl) {
        if (data.image) {
          imgEl.src = data.image;
          imgEl.alt = data.name || "";
          imgWrap.classList.remove("hidden");
        } else {
          imgWrap.classList.add("hidden");
        }
      }
      if (catEl) {
        const meta = [data.category, data.brand, data.sku ? "SKU: " + data.sku : "", data.duration].filter(Boolean).join(" • ");
        catEl.textContent = meta;
        catEl.classList.toggle("hidden", !meta);
      }
      if (priceEl) {
        priceEl.textContent = data.price || "";
        priceEl.classList.toggle("hidden", !data.price);
      }
      if (descEl) {
        descEl.textContent = data.description || "";
        descEl.classList.toggle("hidden", !data.description);
      }
      if (specsWrap) {
        specsWrap.textContent = "";
        const specs = Array.isArray(data.specs) ? data.specs : [];
        if (specs.length > 0) {
          specs.forEach(function (s) {
            const row = document.createElement("div");
            row.className = "cat-qv-spec-row";
            const k = document.createElement("span");
            k.className = "cat-qv-spec-key";
            k.textContent = s.key || "";
            const v = document.createElement("span");
            v.className = "cat-qv-spec-val";
            v.textContent = s.value || "";
            row.appendChild(k);
            row.appendChild(v);
            specsWrap.appendChild(row);
          });
          specsWrap.classList.remove("hidden");
        } else {
          specsWrap.classList.add("hidden");
        }
      }
      if (featsWrap) {
        featsWrap.textContent = "";
        const feats = Array.isArray(data.features) ? data.features : [];
        if (feats.length > 0) {
          feats.forEach(function (f) {
            const li = document.createElement("li");
            li.textContent = f;
            featsWrap.appendChild(li);
          });
          featsWrap.classList.remove("hidden");
        } else {
          featsWrap.classList.add("hidden");
        }
      }
      if (infoEl) {
        infoEl.textContent = data.additional_info || "";
        infoEl.classList.toggle("hidden", !data.additional_info);
      }
      if (waBtn) {
        if (data.whatsapp_url && data.whatsapp_url.startsWith("https://wa.me/")) {
          waBtn.href = data.whatsapp_url;
          waBtn.classList.remove("hidden");
        } else {
          waBtn.classList.add("hidden");
        }
      }

      modal.classList.add("open");
      modal.setAttribute("aria-hidden", "false");
      document.body.style.overflow = "hidden";
    });
  });

  // 6. Native Web Share button (with clipboard fallback)
  document.querySelectorAll("[data-cat-share-url]").forEach(function (btn) {
    if (btn.dataset.catBound) return;
    btn.dataset.catBound = "true";
    btn.addEventListener("click", function () {
      const url = btn.getAttribute("data-cat-share-url") || "";
      const title = btn.getAttribute("data-cat-share-title") || "Digital Catalog";
      if (navigator.share) {
        navigator.share({ title: title, url: url }).catch(function () {});
      } else if (navigator.clipboard && navigator.clipboard.writeText) {
        navigator.clipboard.writeText(url).catch(function () {});
        const msg = document.getElementById("ds-toast-msg");
        const toast = document.getElementById("ds-toast");
        if (msg && toast) {
          msg.textContent = "Catalog link copied!";
          toast.classList.add("show");
          setTimeout(function () { toast.classList.remove("show"); }, 2200);
        }
      }
    });
  });

  // 6b. Theme gallery collection filter pills
  document.querySelectorAll("[data-cat-collection-filter]").forEach(function (btn) {
    if (btn.dataset.catBound) return;
    btn.dataset.catBound = "true";
    btn.addEventListener("click", function () {
      const target = btn.getAttribute("data-cat-collection-filter") || "__all__";
      document.querySelectorAll("[data-cat-collection-filter]").forEach(function (b) {
        b.classList.toggle("active", b === btn);
      });
      document.querySelectorAll("[data-cat-collection-block]").forEach(function (sec) {
        const key = sec.getAttribute("data-cat-collection-block");
        sec.classList.toggle("hidden", target !== "__all__" && key !== target);
      });
    });
  });

  // 6c. Studio theme picker collection dropdown filter
  document.querySelectorAll("[data-cat-studio-theme-filter]").forEach(function (sel) {
    if (sel.dataset.catBound) return;
    sel.dataset.catBound = "true";
    sel.addEventListener("change", function () {
      const val = sel.value || "__all__";
      const scope = sel.closest("[data-cat-panel]") || document;
      scope.querySelectorAll("[data-cat-theme-collection]").forEach(function (btn) {
        const col = btn.getAttribute("data-cat-theme-collection") || "classic";
        btn.classList.toggle("hidden", val !== "__all__" && col !== val);
      });
    });
  });

  // 7. Live Studio Preview Sync (updates exact shared _catalog_view markup in real time)
  const form = document.getElementById("catalog-studio-form");
  const liveRoot = document.querySelector("[data-cat-live-preview]");
  if (!form || !liveRoot || form.dataset.catLiveBound) return;
  form.dataset.catLiveBound = "true";

  const hexRe = /^#[0-9A-Fa-f]{6}$/;
  const fontMap = {
    plus_jakarta: "'Plus Jakarta Sans', 'Inter', system-ui, sans-serif",
    inter: "'Inter', system-ui, sans-serif",
    playfair: "'Playfair Display', Georgia, serif",
    cormorant: "'Cormorant Garamond', Georgia, serif",
    space_grotesk: "'Space Grotesk', system-ui, sans-serif",
    outfit: "'Outfit', system-ui, sans-serif",
    syne: "'Syne', system-ui, sans-serif",
    oswald: "'Oswald', system-ui, sans-serif",
    merriweather: "'Merriweather', Georgia, serif",
    jetbrains: "'JetBrains Mono', monospace"
  };
  const gradMap = {
    none: "none",
    soft_slate: "linear-gradient(135deg, #F8FAFC 0%, #E2E8F0 100%)",
    ocean_breeze: "linear-gradient(135deg, #EFF6FF 0%, #CCFBF1 100%)",
    warm_sand: "linear-gradient(135deg, #FFFBEB 0%, #FDE68A 45%, #FFF7ED 100%)",
    blush_silk: "linear-gradient(135deg, #FDF2F8 0%, #FCE7F3 50%, #FFF1F2 100%)",
    royal_indigo: "linear-gradient(135deg, #0F172A 0%, #1E1B4B 55%, #312E81 100%)",
    midnight_cyan: "linear-gradient(135deg, #020617 0%, #0F172A 60%, #083344 100%)",
    emerald_canopy: "linear-gradient(135deg, #ECFDF5 0%, #D1FAE5 50%, #F0FDFA 100%)",
    sunset_clay: "linear-gradient(135deg, #FFF7ED 0%, #FFEDD5 55%, #FEF2F2 100%)",
    obsidian_stage: "radial-gradient(circle at 50% 25%, #23283A 0%, #0E1017 58%, #07080C 100%)",
    aurora_plum: "linear-gradient(135deg, #100C24 0%, #1F1240 48%, #0F2537 100%)",
    holi_splash: "radial-gradient(circle at 12% 18%, rgba(236,72,153,0.22) 0%, transparent 45%), radial-gradient(circle at 86% 14%, rgba(6,182,212,0.24) 0%, transparent 42%), radial-gradient(circle at 50% 88%, rgba(250,204,21,0.22) 0%, transparent 46%), linear-gradient(135deg, #FFF7FB 0%, #FFFBEB 50%, #ECFEFF 100%)",
    diwali_night: "radial-gradient(circle at 50% 10%, rgba(251,191,36,0.24) 0%, transparent 52%), linear-gradient(160deg, #1A0B2E 0%, #2B0F3A 55%, #0F0A1E 100%)",
    eid_emerald: "radial-gradient(circle at 82% 16%, rgba(212,175,55,0.24) 0%, transparent 45%), linear-gradient(160deg, #042F2E 0%, #064E3B 55%, #022C22 100%)",
    xmas_pine: "radial-gradient(circle at 50% 0%, rgba(255,255,255,0.16) 0%, transparent 50%), linear-gradient(165deg, #0B3B2E 0%, #134E4A 52%, #082F25 100%)",
    new_year_gala: "radial-gradient(circle at 25% 15%, rgba(245,158,11,0.2) 0%, transparent 42%), radial-gradient(circle at 75% 25%, rgba(244,63,94,0.18) 0%, transparent 44%), linear-gradient(160deg, #07070D 0%, #121224 55%, #050509 100%)",
    navratri_plum: "radial-gradient(circle at 50% 0%, rgba(245,158,11,0.22) 0%, transparent 48%), linear-gradient(155deg, #2E0A3D 0%, #581C87 48%, #701A75 100%)",
    durga_crimson: "radial-gradient(circle at 90% 8%, rgba(245,158,11,0.2) 0%, transparent 40%), linear-gradient(160deg, #FFF7F5 0%, #FFE4E6 48%, #FEF3C7 100%)",
    ganesh_saffron: "radial-gradient(circle at 50% 0%, rgba(234,88,12,0.2) 0%, transparent 48%), linear-gradient(160deg, #FFFBEB 0%, #FFEDD5 55%, #FEF3C7 100%)",
    rakhi_rose: "radial-gradient(circle at 18% 12%, rgba(244,114,182,0.22) 0%, transparent 46%), linear-gradient(150deg, #FFF1F2 0%, #FFE4E6 55%, #FFFBEB 100%)",
    onam_kasavu: "radial-gradient(circle at 50% 10%, rgba(234,179,8,0.18) 0%, transparent 50%), linear-gradient(180deg, #FFFFF5 0%, #FEF9E7 62%, #ECFDF5 100%)",
    pongal_sun: "radial-gradient(circle at 50% 12%, rgba(249,115,22,0.24) 0%, transparent 48%), linear-gradient(170deg, #FFFBEB 0%, #FFEDD5 54%, #ECFCCB 100%)",
    sankranti_sky: "linear-gradient(180deg, #0EA5E9 0%, #38BDF8 38%, #E0F2FE 76%, #FEF9C3 100%)",
    baisakhi_gold: "radial-gradient(circle at 70% 10%, rgba(234,179,8,0.28) 0%, transparent 45%), linear-gradient(165deg, #FEFCE8 0%, #FEF08A 42%, #ECFDF5 100%)",
    tricolor_dawn: "linear-gradient(180deg, #FFEDD5 0%, #FFFFFF 48%, #DCFCE7 100%)",
    republic_ceremony: "radial-gradient(circle at 50% 0%, rgba(251,146,60,0.22) 0%, transparent 45%), linear-gradient(165deg, #0F172A 0%, #1E293B 60%, #064E3B 100%)",
    valentine_velvet: "radial-gradient(circle at 20% 20%, rgba(225,29,72,0.18) 0%, transparent 46%), linear-gradient(155deg, #FFF1F2 0%, #FFE4E6 52%, #FCE7F3 100%)",
    wedding_champagne: "radial-gradient(circle at 50% 12%, rgba(217,179,112,0.18) 0%, transparent 50%), linear-gradient(170deg, #FFFCF7 0%, #F7F1E5 58%, #F0F5F1 100%)",
    cinema_dusk: "linear-gradient(180deg, #0F172A 0%, #1E293B 40%, #475569 78%, #1E293B 100%)",
    cinema_verdant: "radial-gradient(circle at 50% 18%, rgba(52,211,153,0.2) 0%, transparent 50%), linear-gradient(175deg, #061C17 0%, #0C322A 55%, #071914 100%)",
    blueprint_cobalt: "linear-gradient(160deg, #0A2540 0%, #103A66 55%, #0B2545 100%)"
  };
  const spacingMap = { compact: "28px", comfortable: "48px", airy: "68px" };
  const fontSizeMap = { sm: "14px", md: "15px", lg: "16px" };

  function valOf(id) {
    const el = document.getElementById(id);
    return el ? el.value : "";
  }

  function flagOn(key) {
    const cb = form.querySelector('[name="catalog[visibility_flags][' + key + ']"][type="checkbox"]');
    return cb ? cb.checked : true;
  }

  function setCssVar(name, val) {
    if (val !== undefined && val !== null && val !== "") {
      liveRoot.style.setProperty(name, val);
    }
  }

  function syncText(selector, text, show) {
    liveRoot.querySelectorAll(selector).forEach(function (el) {
      el.textContent = text;
      el.classList.toggle("hidden", !show || !text.trim());
    });
  }

  function syncSectionOrder() {
    const orderInput = document.getElementById("catalog_section_order");
    const container = liveRoot.querySelector("[data-cat-sections]");
    if (!orderInput || !container) return;
    const keys = orderInput.value.split(",").map(function (s) { return s.trim(); }).filter(Boolean);
    keys.forEach(function (k) {
      const sec = container.querySelector('[data-cat-section="' + k + '"]');
      if (sec) container.appendChild(sec);
    });
  }

  function syncPreview() {
    // Text fields
    syncText("[data-live-business-name]", valOf("catalog_business_name") || "Your Business", true);
    syncText("[data-live-tagline]", valOf("catalog_tagline"), flagOn("tagline"));
    syncText("[data-live-category]", valOf("catalog_business_category"), flagOn("business_category"));
    syncText("[data-live-short-intro]", valOf("catalog_short_intro"), flagOn("short_intro"));
    syncText("[data-live-description]", valOf("catalog_detailed_description"), flagOn("detailed_description"));
    syncText("[data-live-mission]", valOf("catalog_mission_vision"), flagOn("mission_vision"));
    syncText("[data-live-objectives]", valOf("catalog_objectives"), flagOn("objectives"));
    syncText("[data-live-hours]", valOf("catalog_business_hours"), flagOn("business_hours"));
    syncText("[data-live-address]", valOf("catalog_address"), flagOn("address"));
    const estYear = valOf("catalog_established_year").trim();
    syncText("[data-live-established]", estYear ? "Est. " + estYear : "", flagOn("established_year"));

    // Color variables
    [
      ["--cat-bg", "cust_bg_color"],
      ["--cat-surface", "cust_surface_color"],
      ["--cat-alt-bg", "cust_section_alt_bg"],
      ["--cat-text", "cust_text_color"],
      ["--cat-heading", "cust_heading_color"],
      ["--cat-btn", "cust_button_color"],
      ["--cat-border", "cust_border_color"],
      ["--cat-primary", "cust_primary_color"],
      ["--cat-accent", "cust_accent_color"]
    ].forEach(function (pair) {
      const v = valOf(pair[1]);
      if (hexRe.test(v)) setCssVar(pair[0], v);
    });

    // Typography & Layout
    const hFont = valOf("cust_heading_font");
    const bFont = valOf("cust_body_font");
    if (fontMap[hFont]) setCssVar("--cat-heading-font", fontMap[hFont]);
    if (fontMap[bFont]) setCssVar("--cat-body-font", fontMap[bFont]);
    const fs = valOf("cust_font_size");
    if (fontSizeMap[fs]) setCssVar("--cat-font-size", fontSizeMap[fs]);
    const fw = valOf("cust_heading_weight");
    if (fw) setCssVar("--cat-heading-weight", fw);
    const rad = valOf("cust_border_radius");
    if (rad !== "") setCssVar("--cat-radius", rad + "px");
    const cols = valOf("cust_grid_columns");
    if (cols !== "") setCssVar("--cat-cols", cols);
    const sp = valOf("cust_spacing");
    if (spacingMap[sp]) setCssVar("--cat-space", spacingMap[sp]);
    const grad = valOf("cust_gradient");
    if (gradMap[grad] !== undefined) {
      setCssVar("--cat-gradient", gradMap[grad]);
      liveRoot.classList.toggle("has-gradient", grad !== "none");
    }
    const bgPos = valOf("cust_bg_position");
    if (bgPos) setCssVar("--cat-bg-pos", bgPos);
    const bgSize = valOf("cust_bg_size");
    if (bgSize) setCssVar("--cat-bg-size", bgSize);
    const bgAttach = valOf("cust_bg_attachment");
    if (bgAttach) setCssVar("--cat-bg-attach", bgAttach);
    const overlay = valOf("cust_bg_overlay_opacity");
    if (overlay !== "") setCssVar("--cat-overlay", String(Number(overlay) / 100));

    // Layout mode attributes
    const cardStyle = valOf("cust_card_style");
    const headerStyle = valOf("cust_header_style");
    const footerStyle = valOf("cust_footer_style");
    const prodView = valOf("cust_product_view");
    const servView = valOf("cust_service_view");
    if (cardStyle) liveRoot.setAttribute("data-card-style", cardStyle);
    if (headerStyle) liveRoot.setAttribute("data-header-style", headerStyle);
    if (footerStyle) liveRoot.setAttribute("data-footer-style", footerStyle);
    const prodGrid = liveRoot.querySelector("[data-cat-grid='products']");
    if (prodGrid && prodView) prodGrid.setAttribute("data-view-mode", prodView);
    const servGrid = liveRoot.querySelector("[data-cat-grid='services']");
    if (servGrid && servView) servGrid.setAttribute("data-view-mode", servView);

    // Visibility toggles on major sections
    const toggleSel = function (sel, on) {
      liveRoot.querySelectorAll(sel).forEach(function (el) { el.classList.toggle("hidden", !on); });
    };
    toggleSel("[data-vis='logo']", flagOn("logo"));
    toggleSel("[data-vis='banner']", flagOn("banner"));
    toggleSel("[data-vis='navigation']", flagOn("navigation"));
    toggleSel("[data-vis='intro']", flagOn("short_intro") || flagOn("established_year") || flagOn("business_category"));
    toggleSel("[data-vis='products']", flagOn("products_section"));
    toggleSel("[data-vis='services']", flagOn("services_section"));
    toggleSel("[data-vis='about']", flagOn("about_section"));
    toggleSel("[data-vis='gallery']", flagOn("gallery_section"));
    toggleSel("[data-vis='contact']", flagOn("contact_section"));
    toggleSel("[data-vis='qr']", flagOn("qr_section"));
    toggleSel("[data-vis='footer']", flagOn("footer"));
    toggleSel("[data-vis='product_prices']", flagOn("product_prices"));
    toggleSel("[data-vis='product_descriptions']", flagOn("product_descriptions"));
    toggleSel("[data-vis='product_specs']", flagOn("product_specs"));
    toggleSel("[data-vis='product_features']", flagOn("product_features"));
    toggleSel("[data-vis='product_sku']", flagOn("product_sku"));
    toggleSel("[data-vis='product_brand']", flagOn("product_brand"));
    toggleSel("[data-vis='product_availability']", flagOn("product_availability"));
    toggleSel("[data-vis='service_prices']", flagOn("service_prices"));
    toggleSel("[data-vis='service_duration']", flagOn("service_duration"));
    toggleSel("[data-vis='service_features']", flagOn("service_features"));
    toggleSel("[data-vis='social_links']", flagOn("social_links"));
    toggleSel("[data-vis='whatsapp']", flagOn("whatsapp"));
    toggleSel("[data-vis='phone']", flagOn("phone"));
    toggleSel("[data-vis='email']", flagOn("email"));
    toggleSel("[data-vis='maps_url']", flagOn("maps_url"));
    toggleSel("[data-vis='website']", flagOn("website"));

    // Non-destructive image display settings (logo, banner, gallery, product, service)
    ["logo", "banner", "gallery", "product", "service"].forEach(function (slot) {
      const fitEl = document.getElementById("img_set_" + slot + "_fit");
      const aspectEl = document.getElementById("img_set_" + slot + "_aspect");
      const pxEl = document.getElementById("img_set_" + slot + "_pos_x");
      const pyEl = document.getElementById("img_set_" + slot + "_pos_y");
      const wEl = document.getElementById("img_set_" + slot + "_width_pct");
      const hEl = document.getElementById("img_set_" + slot + "_height_px");
      const zEl = document.getElementById("img_set_" + slot + "_zoom");

      if (fitEl) setCssVar("--cat-" + slot + "-fit", fitEl.value);
      if (aspectEl) setCssVar("--cat-" + slot + "-aspect", aspectEl.value === "auto" ? "auto" : aspectEl.value.replace("/", " / "));
      if (pxEl && pyEl) setCssVar("--cat-" + slot + "-pos", pxEl.value + " " + pyEl.value);
      if (wEl) {
        setCssVar("--cat-" + slot + "-w", wEl.value + "%");
        const wRead = document.getElementById("img_set_" + slot + "_width_pct_val");
        if (wRead) wRead.textContent = wEl.value + "%";
      }
      if (hEl) {
        const hv = Number(hEl.value || 0);
        setCssVar("--cat-" + slot + "-h", hv > 0 ? Math.min(640, Math.max(40, hv)) + "px" : "auto");
      }
      if (zEl) {
        setCssVar("--cat-" + slot + "-zoom", String((Number(zEl.value || 100) / 100).toFixed(2)));
        const zRead = document.getElementById("img_set_" + slot + "_zoom_val");
        if (zRead) zRead.textContent = zEl.value + "%";
      }
    });

    // Update range readout badges
    const radRead = document.getElementById("cust_border_radius_val");
    if (radRead) radRead.textContent = rad + "px";
    const ovRead = document.getElementById("cust_bg_overlay_opacity_val");
    if (ovRead) ovRead.textContent = overlay + "%";

    syncSectionOrder();
  }

  // Image file previews (logo, banner, background) — updates immediately from raw upload or adjusted image!
  function applyLiveImageUrl(src, selector, mode) {
    if (!src) return;
    if (mode === "bg") {
      liveRoot.style.setProperty("--cat-bg-image", 'url("' + src + '")');
      liveRoot.classList.add("has-bg-image");
    } else {
      liveRoot.querySelectorAll(selector).forEach(function (el) {
        el.textContent = "";
        const img = document.createElement("img");
        img.src = src;
        img.alt = "Preview";
        el.appendChild(img);
        el.classList.remove("hidden");
      });
    }
  }

  function bindImagePreview(inputId, selector, mode) {
    const input = document.getElementById(inputId);
    if (!input) return;
    input.addEventListener("change", function () {
      const file = input.files && input.files[0];
      if (!file) return;
      if (!["image/png", "image/jpeg", "image/webp"].includes(file.type)) {
        input.value = "";
        return;
      }
      applyLiveImageUrl(URL.createObjectURL(file), selector, mode);
    });
    input.addEventListener("cia:updated", function (ev) {
      const dataUrl = ev && ev.detail ? ev.detail.dataUrl : "";
      if (dataUrl) applyLiveImageUrl(dataUrl, selector, mode);
    });
  }
  bindImagePreview("catalog_logo", "[data-live-logo-slot]", "img");
  bindImagePreview("catalog_banner", "[data-live-banner-slot]", "img");
  bindImagePreview("catalog_background_image", null, "bg");

  // Theme swatch quick-selector inside Studio
  form.querySelectorAll("[data-cat-theme-pick]").forEach(function (btn) {
    btn.addEventListener("click", function () {
      const data = JSON.parse(btn.getAttribute("data-cat-theme-pick") || "{}");
      const themeInput = document.getElementById("catalog_theme_preset");
      if (themeInput && data.id) themeInput.value = data.id;
      form.querySelectorAll("[data-cat-theme-pick]").forEach(function (b) { b.classList.remove("active"); });
      btn.classList.add("active");

      Object.keys(data).forEach(function (k) {
        if (k === "id" || k === "layout") return;
        const field = document.getElementById("cust_" + k);
        if (field) field.value = data[k];
      });
      if (data.layout) {
        liveRoot.setAttribute("data-cat-layout", data.layout);
        liveRoot.className = liveRoot.className.replace(/\bcat-theme-[^\s]+/g, "").trim() + " cat-theme-" + data.id;
        liveRoot.classList.toggle("cat-is-dark", Boolean(data.is_dark));
        const is3d = ["3d_animated", "cinematic_3d", "product_showcase"].includes(data.collection);
        liveRoot.setAttribute("data-cat-3d", is3d ? "true" : "false");
        liveRoot.setAttribute("data-cat-motion", data.motion ? "true" : "false");
        liveRoot.setAttribute("data-cat-parallax-root", (data.id === "immersive-creative-catalog" || data.collection === "cinematic_3d") ? "true" : "false");
        const canvas = liveRoot.querySelector("canvas[data-cat-fx]");
        if (canvas) {
          canvas.setAttribute("data-cat-fx", data.fx_canvas || "");
          if (window.DigitalSlateCatalogFx && typeof window.DigitalSlateCatalogFx.reinit === "function") {
            window.DigitalSlateCatalogFx.reinit();
          }
        }
      }
      syncPreview();
    });
  });

  // Section Reorder controls (up/down buttons)
  const orderList = document.getElementById("cat-section-order-list");
  const orderInput = document.getElementById("catalog_section_order");
  if (orderList && orderInput) {
    const refreshOrderInput = function () {
      const keys = Array.from(orderList.querySelectorAll("[data-order-key]")).map(function (item) {
        return item.getAttribute("data-order-key");
      });
      orderInput.value = keys.join(",");
      syncSectionOrder();
    };
    orderList.addEventListener("click", function (e) {
      const btn = e.target.closest("[data-move-dir]");
      if (!btn) return;
      const row = btn.closest("[data-order-key]");
      if (!row) return;
      const dir = btn.getAttribute("data-move-dir");
      if (dir === "up" && row.previousElementSibling) {
        orderList.insertBefore(row, row.previousElementSibling);
      } else if (dir === "down" && row.nextElementSibling) {
        orderList.insertBefore(row.nextElementSibling, row);
      }
      refreshOrderInput();
    });
  }

  form.querySelectorAll("input, select, textarea").forEach(function (el) {
    el.addEventListener("input", syncPreview);
    el.addEventListener("change", syncPreview);
  });

  syncPreview();
}

document.addEventListener("DOMContentLoaded", initCatalogModule);
document.addEventListener("turbo:load", initCatalogModule);
