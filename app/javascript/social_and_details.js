// DigitalSlate Extended Details, Repeatable Services/Products, and Social Media Manager
// Zero inline handlers; safely bound on DOMContentLoaded and turbo:load.

function initSocialAndDetails() {
  const studio = document.getElementById("card-studio-form");
  if (!studio || studio.dataset.dsDetailsBound) return;
  studio.dataset.dsDetailsBound = "true";

  const SVG_NS = "http://www.w3.org/2000/svg";

  function safeHttpUrl(val) {
    if (!val) return "";
    try {
      const u = new URL(val);
      return (u.protocol === "http:" || u.protocol === "https:") ? u.href : "";
    } catch (e) {
      return "";
    }
  }

  function makeSvg(pathD, size, isStroke) {
    const svg = document.createElementNS(SVG_NS, "svg");
    svg.setAttribute("viewBox", "0 0 24 24");
    svg.setAttribute("width", String(size));
    svg.setAttribute("height", String(size));
    svg.setAttribute("class", "ds-social-svg");
    svg.setAttribute("aria-hidden", "true");
    const path = document.createElementNS(SVG_NS, "path");
    path.setAttribute("d", pathD || "");
    if (isStroke) {
      path.setAttribute("fill", "none");
      path.setAttribute("stroke", "currentColor");
      path.setAttribute("stroke-width", "2");
      path.setAttribute("stroke-linecap", "round");
      path.setAttribute("stroke-linejoin", "round");
    } else {
      path.setAttribute("fill", "currentColor");
    }
    svg.appendChild(path);
    return svg;
  }

  function flagChecked(key) {
    const cb = document.getElementById("flag_" + key);
    return cb ? cb.checked : true;
  }

  function valOf(id) {
    const el = document.getElementById(id);
    return el ? el.value.trim() : "";
  }

  // Load static platform metadata from ERB-escaped data attribute
  const metaEl = document.getElementById("social-platforms-data");
  let platformsMeta = { predefined: {}, customIcons: {} };
  try {
    platformsMeta = metaEl ? JSON.parse(metaEl.getAttribute("data-platforms") || "{}") : platformsMeta;
  } catch (e) {
    platformsMeta = { predefined: {}, customIcons: {} };
  }
  const predefined = platformsMeta.predefined || {};
  const customIcons = platformsMeta.customIcons || {};

  // ---- Repeatable Tags (Services & Products) ----
  function syncRepeaterPreview(kind) {
    const listEl = document.getElementById(kind + "-tags-list");
    const previewList = document.getElementById("ed-list-" + kind);
    const previewBlock = document.getElementById("ed-block-" + kind);
    if (!listEl) return;

    const items = Array.from(listEl.querySelectorAll('input[type="hidden"]')).map(function (inp) {
      return inp.value.trim();
    }).filter(Boolean);

    if (previewList) {
      previewList.textContent = "";
      items.forEach(function (item) {
        const chip = document.createElement("span");
        chip.className = kind === "products" ? "ds-tag-chip accent" : "ds-tag-chip";
        chip.textContent = item;
        previewList.appendChild(chip);
      });
    }
    if (previewBlock) {
      previewBlock.classList.toggle("hidden", !flagChecked(kind) || items.length === 0);
    }
  }

  function addRepeaterItem(kind) {
    const inputId = kind === "services" ? "service-item-input" : "product-item-input";
    const input = document.getElementById(inputId);
    const listEl = document.getElementById(kind + "-tags-list");
    if (!input || !listEl) return;
    const text = input.value.trim().slice(0, 80);
    if (!text) return;

    const existing = Array.from(listEl.querySelectorAll('input[type="hidden"]')).map(function (inp) {
      return inp.value.trim().toLowerCase();
    });
    if (existing.includes(text.toLowerCase())) {
      input.value = "";
      return;
    }

    const tag = document.createElement("span");
    tag.className = "ds-repeater-tag";

    const hidden = document.createElement("input");
    hidden.type = "hidden";
    hidden.name = "visiting_card[" + kind + "][]";
    hidden.value = text;

    const span = document.createElement("span");
    span.textContent = text;

    const btn = document.createElement("button");
    btn.type = "button";
    btn.className = "ds-repeater-remove";
    btn.setAttribute("data-repeater-remove", "");
    btn.setAttribute("aria-label", "Remove " + text);
    btn.textContent = "×";

    tag.appendChild(hidden);
    tag.appendChild(span);
    tag.appendChild(btn);
    listEl.appendChild(tag);
    input.value = "";
    syncRepeaterPreview(kind);
  }

  studio.querySelectorAll("[data-repeater-add]").forEach(function (btn) {
    btn.addEventListener("click", function () {
      addRepeaterItem(btn.getAttribute("data-repeater-add"));
    });
  });

  [["service-item-input", "services"], ["product-item-input", "products"]].forEach(function (pair) {
    const inp = document.getElementById(pair[0]);
    if (!inp) return;
    inp.addEventListener("keydown", function (e) {
      if (e.key === "Enter") {
        e.preventDefault();
        addRepeaterItem(pair[1]);
      }
    });
  });

  studio.addEventListener("click", function (e) {
    const rm = e.target.closest("[data-repeater-remove]");
    if (!rm) return;
    const tag = rm.closest(".ds-repeater-tag");
    const list = rm.closest("[data-repeater-list]");
    if (tag) tag.remove();
    if (list) syncRepeaterPreview(list.getAttribute("data-repeater-list"));
  });

  // ---- Extended Fields Live Preview Sync ----
  function syncExtendedPreview() {
    const desig = valOf("visiting_card_designation");
    const profTitle = valOf("visiting_card_professional_title");
    const profLine = [desig, profTitle].filter(Boolean).join(" • ");
    const profEl = document.getElementById("ed-prof-line");
    if (profEl) {
      profEl.textContent = profLine;
      profEl.classList.toggle("hidden", !flagChecked("professional_information") || profLine === "");
    }

    const secPhone = valOf("visiting_card_secondary_phone");
    const secPhoneEl = document.getElementById("ed-block-secondary-phone");
    if (secPhoneEl) {
      secPhoneEl.textContent = "Alt Phone: " + secPhone;
      secPhoneEl.href = secPhone ? "tel:" + secPhone.replace(/\s+/g, "") : "#";
      secPhoneEl.classList.toggle("hidden", !flagChecked("secondary_phone") || secPhone === "");
    }

    const secEmail = valOf("visiting_card_secondary_email");
    const secEmailEl = document.getElementById("ed-block-secondary-email");
    if (secEmailEl) {
      secEmailEl.textContent = "Alt Email: " + secEmail;
      secEmailEl.href = secEmail ? "mailto:" + secEmail : "#";
      secEmailEl.classList.toggle("hidden", !flagChecked("secondary_email") || secEmail === "");
    }

    const website = safeHttpUrl(valOf("visiting_card_business_website"));
    const webEl = document.getElementById("ed-block-website");
    if (webEl) {
      webEl.href = website || "#";
      webEl.classList.toggle("hidden", !flagChecked("business_website") || !website);
    }

    const cat = valOf("visiting_card_business_category");
    const year = valOf("visiting_card_established_year");
    const hours = valOf("visiting_card_business_hours");
    const showCat = flagChecked("business_category") && cat !== "";
    const showYear = flagChecked("established_year") && year !== "";
    const showHours = flagChecked("business_hours") && hours !== "";
    const chipCat = document.getElementById("ed-chip-category");
    const chipYear = document.getElementById("ed-chip-year");
    const chipHours = document.getElementById("ed-chip-hours");
    const chipsWrap = document.getElementById("ed-block-meta-chips");
    if (chipCat) { chipCat.textContent = cat; chipCat.classList.toggle("hidden", !showCat); }
    if (chipYear) { chipYear.textContent = "Est. " + year; chipYear.classList.toggle("hidden", !showYear); }
    if (chipHours) { chipHours.textContent = hours; chipHours.classList.toggle("hidden", !showHours); }
    if (chipsWrap) chipsWrap.classList.toggle("hidden", !showCat && !showYear && !showHours);

    [["bio", "visiting_card_bio", "ed-block-bio", "ed-text-bio"],
     ["about_me", "visiting_card_about_me", "ed-block-about-me", "ed-text-about-me"],
     ["business_description", "visiting_card_business_description", "ed-block-biz-desc", "ed-text-biz-desc"]
    ].forEach(function (cfg) {
      const txt = valOf(cfg[1]);
      const block = document.getElementById(cfg[2]);
      const target = document.getElementById(cfg[3]);
      if (target) target.textContent = txt;
      if (block) block.classList.toggle("hidden", !flagChecked(cfg[0]) || txt === "");
    });

    const langs = valOf("visiting_card_languages").split(/[,;|]+/).map(function (s) { return s.trim(); }).filter(Boolean);
    const langsList = document.getElementById("ed-list-languages");
    const langsBlock = document.getElementById("ed-block-languages");
    if (langsList) {
      langsList.textContent = "";
      langs.forEach(function (l) {
        const chip = document.createElement("span");
        chip.className = "ds-tag-chip";
        chip.textContent = l;
        langsList.appendChild(chip);
      });
    }
    if (langsBlock) langsBlock.classList.toggle("hidden", !flagChecked("languages") || langs.length === 0);

    const reg = valOf("visiting_card_registration_number");
    const gst = valOf("visiting_card_gst_number").toUpperCase();
    const regEl = document.getElementById("ed-text-reg");
    const gstEl = document.getElementById("ed-text-gst");
    const regBlock = document.getElementById("ed-block-registration");
    if (regEl) { regEl.textContent = "Reg: " + reg; regEl.classList.toggle("hidden", reg === ""); }
    if (gstEl) { gstEl.textContent = "GST: " + gst; gstEl.classList.toggle("hidden", gst === ""); }
    if (regBlock) regBlock.classList.toggle("hidden", !flagChecked("registration_details") || (reg === "" && gst === ""));

    syncRepeaterPreview("services");
    syncRepeaterPreview("products");
    syncSocialPreview();
  }

  // ---- Social Links Manager ----
  const socialList = document.getElementById("social-links-list");
  const picker = document.getElementById("social-platform-picker");
  const addPreBtn = document.getElementById("add-predefined-social-btn");
  const addCustomBtn = document.getElementById("add-custom-social-btn");
  const dupWarning = document.getElementById("social-dup-warning");
  let nextSocialIndex = Date.now();

  function showDupWarning(msg) {
    if (!dupWarning) return;
    dupWarning.textContent = msg;
    dupWarning.classList.toggle("hidden", !msg);
  }

  function activeRows() {
    if (!socialList) return [];
    return Array.from(socialList.querySelectorAll("[data-social-row]")).filter(function (row) {
      const destroyInp = row.querySelector(".social-destroy-input");
      return !(destroyInp && destroyInp.value === "1");
    });
  }

  function reindexPositions() {
    activeRows().forEach(function (row, idx) {
      const posInp = row.querySelector(".social-position-input");
      if (posInp) posInp.value = String(idx);
    });
  }

  function rowIconSpec(row) {
    const kind = row.getAttribute("data-kind");
    const platform = row.getAttribute("data-platform");
    if (kind === "custom") {
      const sel = row.querySelector(".social-icon-select");
      const key = sel ? sel.value : "link";
      const spec = customIcons[key] || customIcons.link || { color: "#2563EB", path: "" };
      return { color: spec.color, path: spec.path, stroke: !["globe", "award"].includes(key) };
    }
    const spec = predefined[platform] || { color: "#2563EB", path: "" };
    return { color: spec.color, path: spec.path, stroke: false };
  }

  function renderStripInto(container, rows, asLinks) {
    if (!container) return;
    container.textContent = "";
    const validRows = rows.filter(function (row) {
      const urlInp = row.querySelector(".social-url-input");
      return urlInp && safeHttpUrl(urlInp.value.trim());
    });

    if (validRows.length === 0 && !asLinks) {
      const hint = document.createElement("span");
      hint.className = "ds-hint";
      hint.textContent = "Add social profiles or custom links above to preview icons here.";
      container.appendChild(hint);
      return;
    }

    validRows.forEach(function (row) {
      const spec = rowIconSpec(row);
      const urlInp = row.querySelector(".social-url-input");
      const labelInp = row.querySelector(".social-label-input");
      const platform = row.getAttribute("data-platform");
      const label = (labelInp && labelInp.value.trim()) || (predefined[platform] && predefined[platform].label) || "Link";
      const thumbImg = row.querySelector(".social-custom-icon-thumb");

      const el = document.createElement(asLinks ? "a" : "span");
      el.className = "ds-social-pill";
      el.style.setProperty("--social-color", spec.color);
      el.title = label;
      if (asLinks) {
        el.href = safeHttpUrl(urlInp.value.trim());
        el.target = "_blank";
        el.rel = "noopener noreferrer";
        el.setAttribute("aria-label", label);
      }

      if (thumbImg && thumbImg.getAttribute("src")) {
        const img = document.createElement("img");
        img.src = thumbImg.getAttribute("src");
        img.alt = label;
        el.appendChild(img);
      } else {
        el.appendChild(makeSvg(spec.path, asLinks ? 17 : 15, spec.stroke));
      }
      container.appendChild(el);
    });
  }

  function syncSocialPreview() {
    const rows = activeRows();
    const validRows = rows.filter(function (r) {
      const u = r.querySelector(".social-url-input");
      return u && safeHttpUrl(u.value.trim());
    });
    const socialsOn = flagChecked("social_links");
    const fixedOn = flagChecked("fixed_bottom_social_bar");

    renderStripInto(document.getElementById("editor-social-strip-preview"), rows, false);
    renderStripInto(document.getElementById("ed-social-row"), rows, true);
    renderStripInto(document.getElementById("ed-fixed-social-row"), validRows.slice(0, 4), true);

    const inlineBlock = document.getElementById("ed-block-social-links");
    if (inlineBlock) {
      inlineBlock.classList.toggle("hidden", !socialsOn || fixedOn || validRows.length === 0);
    }

    const fixedBar = document.getElementById("ed-fixed-social-bar");
    if (fixedBar) {
      fixedBar.classList.toggle("hidden", !socialsOn || !fixedOn || validRows.length === 0);
    }
  }

  function buildSocialRow(kind, platform) {
    if (!socialList) return;
    const isCustom = (kind === "custom");
    if (!isCustom) {
      const already = activeRows().some(function (r) {
        return r.getAttribute("data-kind") === "predefined" && r.getAttribute("data-platform") === platform;
      });
      if (already) {
        const lbl = (predefined[platform] && predefined[platform].label) || platform;
        showDupWarning(lbl + " is already in your list — edit the existing entry below or use 'Add Custom Link' for an extra profile.");
        return;
      }
    }
    showDupWarning("");

    const idx = nextSocialIndex++;
    const pInfo = predefined[platform] || { label: "Website", color: "#2563EB", placeholder: "https://example.com", path: "" };
    const defaultCustom = customIcons.link || { label: "Link", color: "#2563EB", path: "" };
    const prefix = "visiting_card[social_links_attributes][" + idx + "]";

    const row = document.createElement("div");
    row.className = "social-row";
    row.setAttribute("data-social-row", "");
    row.setAttribute("data-platform", isCustom ? "custom" : platform);
    row.setAttribute("data-kind", isCustom ? "custom" : "predefined");

    function mkHidden(name, value, cls) {
      const h = document.createElement("input");
      h.type = "hidden";
      h.name = prefix + "[" + name + "]";
      h.value = value;
      if (cls) h.className = cls;
      return h;
    }
    row.appendChild(mkHidden("link_kind", isCustom ? "custom" : "predefined"));
    row.appendChild(mkHidden("platform", isCustom ? "custom" : platform));
    row.appendChild(mkHidden("position", String(activeRows().length), "social-position-input"));
    row.appendChild(mkHidden("_destroy", "0", "social-destroy-input"));

    const iconBox = document.createElement("div");
    iconBox.className = "social-row-icon";
    iconBox.style.color = isCustom ? defaultCustom.color : pInfo.color;
    iconBox.appendChild(makeSvg(isCustom ? defaultCustom.path : pInfo.path, 18, isCustom));
    row.appendChild(iconBox);

    const fields = document.createElement("div");
    fields.className = "social-row-fields";

    const top = document.createElement("div");
    top.className = "social-row-top";
    if (isCustom) {
      const lbl = document.createElement("input");
      lbl.type = "text";
      lbl.name = prefix + "[label]";
      lbl.className = "ds-input ds-input-sm social-label-input";
      lbl.placeholder = "Custom link name (e.g., Menu, Portfolio)";
      lbl.required = true;
      top.appendChild(lbl);
    } else {
      const pill = document.createElement("span");
      pill.className = "social-platform-pill";
      pill.style.background = pInfo.color;
      pill.textContent = pInfo.label;
      const optLbl = document.createElement("input");
      optLbl.type = "text";
      optLbl.name = prefix + "[label]";
      optLbl.className = "ds-input ds-input-sm social-label-input";
      optLbl.placeholder = "Optional label";
      top.appendChild(pill);
      top.appendChild(optLbl);
    }
    fields.appendChild(top);

    const urlInp = document.createElement("input");
    urlInp.type = "url";
    urlInp.name = prefix + "[url]";
    urlInp.className = "ds-input ds-input-sm social-url-input";
    urlInp.placeholder = isCustom ? "https://yourlink.com" : pInfo.placeholder;
    urlInp.required = true;
    fields.appendChild(urlInp);

    if (isCustom) {
      const ctrls = document.createElement("div");
      ctrls.className = "social-custom-icon-controls";

      const sel = document.createElement("select");
      sel.name = prefix + "[icon_key]";
      sel.className = "ds-input ds-input-sm social-icon-select";
      Object.keys(customIcons).forEach(function (k) {
        const opt = document.createElement("option");
        opt.value = k;
        opt.textContent = customIcons[k].label;
        sel.appendChild(opt);
      });

      const uploadLbl = document.createElement("label");
      uploadLbl.className = "ds-btn ds-btn-sm mb-0";
      uploadLbl.textContent = "Upload Icon";
      const fileInp = document.createElement("input");
      fileInp.type = "file";
      fileInp.name = prefix + "[custom_icon]";
      fileInp.accept = "image/png,image/jpeg,image/webp";
      fileInp.className = "hidden social-icon-file";
      uploadLbl.appendChild(fileInp);

      const hint = document.createElement("span");
      hint.className = "ds-hint";
      hint.textContent = "PNG/JPG/WebP ≤2 MB";

      ctrls.appendChild(sel);
      ctrls.appendChild(uploadLbl);
      ctrls.appendChild(hint);
      fields.appendChild(ctrls);
    }

    row.appendChild(fields);

    const acts = document.createElement("div");
    acts.className = "social-row-actions";
    const up = document.createElement("button");
    up.type = "button"; up.className = "social-act-btn"; up.setAttribute("data-social-move", "up"); up.textContent = "↑"; up.title = "Move up";
    const dn = document.createElement("button");
    dn.type = "button"; dn.className = "social-act-btn"; dn.setAttribute("data-social-move", "down"); dn.textContent = "↓"; dn.title = "Move down";
    const del = document.createElement("button");
    del.type = "button"; del.className = "social-act-btn danger"; del.setAttribute("data-social-remove", ""); del.textContent = "×"; del.title = "Delete link";
    acts.appendChild(up); acts.appendChild(dn); acts.appendChild(del);
    row.appendChild(acts);

    socialList.appendChild(row);
    reindexPositions();
    urlInp.focus();
  }

  document.querySelectorAll("[data-quick-platform]").forEach(function (btn) {
    btn.addEventListener("click", function () {
      buildSocialRow("predefined", btn.getAttribute("data-quick-platform"));
    });
  });

  if (addPreBtn && picker) {
    addPreBtn.addEventListener("click", function () {
      if (!picker.value) return;
      buildSocialRow("predefined", picker.value);
      picker.value = "";
    });
  }

  if (addCustomBtn) {
    addCustomBtn.addEventListener("click", function () {
      buildSocialRow("custom", "custom");
    });
  }

  if (socialList) {
    socialList.addEventListener("click", function (e) {
      const moveBtn = e.target.closest("[data-social-move]");
      if (moveBtn) {
        const row = moveBtn.closest("[data-social-row]");
        if (!row) return;
        const dir = moveBtn.getAttribute("data-social-move");
        if (dir === "up" && row.previousElementSibling) {
          socialList.insertBefore(row, row.previousElementSibling);
        } else if (dir === "down" && row.nextElementSibling) {
          socialList.insertBefore(row.nextElementSibling, row);
        }
        reindexPositions();
        syncSocialPreview();
        return;
      }

      const rmBtn = e.target.closest("[data-social-remove]");
      if (rmBtn) {
        const row = rmBtn.closest("[data-social-row]");
        if (!row) return;
        const idInp = row.querySelector('input[name$="[id]"]');
        if (idInp && idInp.value) {
          const destroyInp = row.querySelector(".social-destroy-input");
          if (destroyInp) destroyInp.value = "1";
          row.classList.add("hidden");
        } else {
          row.remove();
        }
        reindexPositions();
        syncSocialPreview();
      }
    });

    socialList.addEventListener("change", function (e) {
      if (e.target.classList.contains("social-icon-select")) {
        const row = e.target.closest("[data-social-row]");
        const iconBox = row && row.querySelector(".social-row-icon");
        if (iconBox && !iconBox.querySelector(".social-custom-icon-thumb")) {
          const spec = rowIconSpec(row);
          iconBox.style.color = spec.color;
          iconBox.textContent = "";
          iconBox.appendChild(makeSvg(spec.path, 18, spec.stroke));
        }
      }

      if (e.target.classList.contains("social-icon-file")) {
        const file = e.target.files && e.target.files[0];
        if (!file) return;
        const allowed = ["image/png", "image/jpeg", "image/webp"];
        if (!allowed.includes(file.type) || file.size > 2 * 1024 * 1024) {
          e.target.value = "";
          return;
        }
        const row = e.target.closest("[data-social-row]");
        const iconBox = row && row.querySelector(".social-row-icon");
        const reader = new FileReader();
        reader.onload = function (ev) {
          if (iconBox) {
            iconBox.textContent = "";
            const img = document.createElement("img");
            img.src = ev.target.result;
            img.alt = "Custom icon";
            img.className = "social-custom-icon-thumb";
            iconBox.appendChild(img);
          }
          syncSocialPreview();
        };
        reader.readAsDataURL(file);
      }

      syncSocialPreview();
    });

    socialList.addEventListener("input", syncSocialPreview);
  }

  studio.querySelectorAll("input, textarea, select").forEach(function (el) {
    el.addEventListener("input", syncExtendedPreview);
    el.addEventListener("change", syncExtendedPreview);
  });

  syncExtendedPreview();
}

document.addEventListener("DOMContentLoaded", initSocialAndDetails);
document.addEventListener("turbo:load", initSocialAndDetails);
