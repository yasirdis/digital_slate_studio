Read GEMINI.md carefully and follow every brand, tech-stack, database-isolation, and security rule strictly.

We are building **DigitalSlate**, starting with **#01 Motion-Graphics Digital Visiting Card (₹20/mo)**.
Use **Ruby on Rails + PostgreSQL + HTML (ERB) + CSS + Bootstrap 5 ONLY** (no Tailwind, no React/Vue, minimal vanilla JS bound via DOMContentLoaded with zero inline event handlers).

Execute these 3 steps cleanly:

### Step 1: Set Up the Rails Project
1. Initialize a new Rails application named `digitalslate` configured with PostgreSQL (`-d postgresql`).
2. Add Bootstrap 5 (via CSS/JS assets or CDN with integrity attributes), `bcrypt` for `has_secure_password`, and configure Active Storage.
3. Configure security defaults in `config/initializers/` and `application.rb`:
   - `httponly: true`, `same_site: :lax`, `secure: Rails.env.production?` on session cookies
   - Strict CSP headers (or clean security headers in `config/initializers/content_security_policy.rb`)
   - Rate limiting / `Rack::Attack` placeholder for login, signup, and password reset endpoints
4. Create `app/views/shared/_logo.html.erb` containing the approved **DigitalSlate** interlocking DS rounded-square SVG logo (`#0F172A`, `#2563EB`, `#0D9488`) + wordmark, and `app/assets/stylesheets/digitalslate.css` defining our CSS variables (`--ds-navy: #0F172A`, `--ds-cobalt: #2563EB`, `--ds-teal: #0D9488`, `--ds-bg: #F8FAFC`).

### Step 2: Create the Isolated Database Schema & Models
1. Generate migrations and models using the Isolation-First architecture:
   - **`users`**: `name`, `email` (unique, indexed), `phone` (unique, indexed), `password_digest`, `role` (integer enum: `0: customer`, `1: support`, `2: admin`, default `0`), `reset_password_token` (unique, indexed), `reset_password_sent_at`, `archived_at`.
   - **`visiting_cards`** (Category #01 isolated table): `user_id` (foreign key), `slug` (unique, indexed), `business_name`, `tagline`, `phone`, `whatsapp_number`, `email`, `address`, `maps_url`, `theme_preset` (default `"slate"`), `primary_color` (default `"#0F172A"`), `accent_color` (default `"#2563EB"`), `feature_flags` (`jsonb`, default `{}` for toggles like `show_logo`, `show_colors`, `show_call_whatsapp`, `show_email`, `show_maps`, `show_vcf`, `show_qr`, `show_footer_badge`), `status` (integer enum: `0: preview`, `1: active`, `2: expired`, `3: archived`, default `0`), `expires_at`, `archived_at`. Attach `has_one_attached :logo`.
   - **`payments`** (shared polymorphic billing table): `user_id` (foreign key), `payable` (polymorphic: `payable_type`, `payable_id`), `amount_paise` (integer, server-side computed), `currency` (default `"INR"`), `gateway`, `gateway_order_id`, `gateway_payment_id`, `status` (integer enum: `0: pending`, `1: paid`, `2: failed`, `3: refunded`), `paid_at`.
2. Add model validations and security guards:
   - Hex color validation (`/\A#[0-9A-Fa-f]{6}\z/`) on `primary_color` and `accent_color`.
   - URL scheme validation (`http`/`https` only) on `maps_url`.
   - Active Storage validation on `logo`: PNG/JPG/WebP only (reject SVGs), max 2 MB.
   - Safe slug generation and uniqueness validation.
3. Provide a `db/create_app_role.sql` script showing how to create a least-privilege `digitalslate_app` PostgreSQL user (`SELECT`, `INSERT`, `UPDATE`, `DELETE` only) for production.

### Step 3: Create the Front Views & Secure Controllers
Build responsive Bootstrap 5 views with our exact DigitalSlate styling:
1. **Shared Navbar & Footer:** Using `_logo.html.erb`, clean links, and transparent pricing badge (`₹20/mo • Free Live Preview`).
2. **Homepage (`/`):** Hero title *"Your clean slate for business, career & events — starting at ₹10."*, trust strip (*Free live preview • Flat ₹10–₹20 pricing • Zero hidden renewals*), and a card spotlighting **#01 Motion-Graphics Digital Visiting Card**.
3. **Auth Views:** Sign Up, Login, Forgot Password, and Reset Password (using `reset_session` on login/logout and strict strong parameters—never permitting `:role`).
4. **Dashboard (`/dashboard`):** Shows the user's visiting cards scoped strictly to `current_user`, with status badge (`Preview` / `Active` / `Expired`), **Open Editor**, **Preview**, and **Renew (₹20/mo)** buttons.
5. **Locked 4-Tab Visiting Card Editor (`/visiting_cards/:id/edit`):**
   - Left column with 4 Bootstrap tabs: `1. Details` | `2. Branding` (logo upload, Slate/Emerald/Minimal presets, custom hex color pickers) | `3. Features` (ON/OFF toggles stored in `feature_flags`) | `4. Spec`.
   - Right column with live mobile phone-frame preview updating dynamically via vanilla JS + `Download .vcf` and `Copy Spec` buttons.
6. **Public Card View (`/c/:slug`):** Mobile-first animated card with Call, WhatsApp, Maps, Save Contact (`.vcf`), QR code drawer, and `Made with DigitalSlate — ₹20/mo` viral footer badge. Escape all user text and validate URLs/colors.
7. **Transparent Renew / Checkout View (`/visiting_cards/:id/renew`):** Shows flat ₹20/mo (computed server-side as `2000` paise), clear message stating **no auto-renewal**, ready for Razorpay/Cashfree integration.

-**Use device for login:** Use device gem

- **module Hierarchy:** anything created for consumer user perticularly put those under Consumer module module  

- **Testing (RSpec Mandatory):** Always write and update automated RSpec test cases (models, request/controller security checks, and core user flows) for every feature, bug fix, or change.

After generating the files, summarize the created folder structure, routes, and database commands needed to run the app locally (`bundle install`, `rails db:create db:migrate`, `bin/rails server`).