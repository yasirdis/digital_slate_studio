module Consumers
  class CatalogsController < BaseController
    before_action :require_authentication!, except: %i[themes]
    before_action :set_catalog, only: %i[
      show edit update destroy preview qr_code plan checkout apply_theme
      remove_logo remove_banner remove_background_image remove_gallery_image
    ]

    def index
      @catalogs = current_user.catalogs.not_archived
                              .includes(:catalog_products, :catalog_services)
                              .order(updated_at: :desc)
    end

    def themes
      @user_catalogs = logged_in? ? current_user.catalogs.not_archived.order(updated_at: :desc) : Catalog.none
      if params[:catalog_id].present?
        require_authentication!
        return if performed?

        @edit_catalog = current_user.catalogs.not_archived.find(params[:catalog_id])
      end
      @selected_theme_id = valid_theme_param || @edit_catalog&.theme_preset || "corporate-business"
    end

    def show
      @products = @catalog.catalog_products.not_archived
      @services = @catalog.catalog_services.not_archived
      @public_url = public_catalog_url(@catalog.slug)
      @next_plan = CatalogPlans.next_plan(@catalog.plan_key)
    end

    def new
      selected_theme = valid_theme_param || "corporate-business"
      @catalog = current_user.catalogs.build(
        business_name: current_user.name,
        email: current_user.email,
        phone: current_user.phone,
        theme_preset: selected_theme,
        plan_key: CatalogPlans::DEFAULT_PLAN_KEY,
        visibility_flags: Catalog::DEFAULT_VISIBILITY_FLAGS.dup,
        customization: CatalogThemes.default_customization_for(selected_theme)
      )
    end

    def create
      @catalog = current_user.catalogs.build(catalog_params)
      @catalog.status = :draft
      @catalog.plan_key = CatalogPlans::DEFAULT_PLAN_KEY # Upgraded via server-side plan checkout

      if @catalog.save
        redirect_to catalog_path(@catalog),
                    notice: "Catalog created! Add your products/services, customize your theme, and preview free before publishing."
      else
        flash.now[:alert] = @catalog.errors.full_messages.to_sentence
        render :new, status: :unprocessable_entity
      end
    end

    def edit
      if (new_theme_id = valid_theme_param)
        preserved_images = @catalog.effective_customization["image_settings"]
        @catalog.theme_preset = new_theme_id
        next_cust = CatalogThemes.default_customization_for(new_theme_id)
        next_cust["image_settings"] = preserved_images if preserved_images.present?
        @catalog.customization = next_cust
        flash.now[:notice] = "Theme '#{CatalogThemes.find(new_theme_id)[:name]}' loaded into preview — click Save Changes to apply it."
      end
      @products = @catalog.catalog_products.not_archived
      @services = @catalog.catalog_services.not_archived
      @public_url = public_catalog_url(@catalog.slug)
    end

    def update
      attrs = catalog_params
      # Handle gallery append separately so uploading new photos never wipes existing ones
      new_gallery = attrs.delete(:gallery_images)

      if @catalog.update(attrs)
        if new_gallery.present?
          Array(new_gallery).reject(&:blank?).each do |file|
            @catalog.gallery_images.attach(file)
          end
          unless @catalog.valid?
            @products = @catalog.catalog_products.not_archived
            @services = @catalog.catalog_services.not_archived
            @public_url = public_catalog_url(@catalog.slug)
            flash.now[:alert] = @catalog.errors.full_messages.to_sentence
            render :edit, status: :unprocessable_entity
            return
          end
        end
        redirect_to edit_catalog_path(@catalog, tab: params[:active_tab]), notice: "Catalog updated."
      else
        @products = @catalog.catalog_products.not_archived
        @services = @catalog.catalog_services.not_archived
        @public_url = public_catalog_url(@catalog.slug)
        flash.now[:alert] = @catalog.errors.full_messages.to_sentence
        render :edit, status: :unprocessable_entity
      end
    end

    def destroy
      @catalog.archive!
      redirect_to catalogs_path, notice: "Catalog archived."
    end

    def preview
      @products = @catalog.public_products
      @services = @catalog.public_services
      @public_url = public_catalog_url(@catalog.slug)
      @is_preview = true
    end

    def apply_theme
      new_theme_id = valid_theme_param
      unless new_theme_id
        redirect_to themes_catalogs_path(catalog_id: @catalog.id), alert: "Please select a valid catalog theme."
        return
      end

      if @catalog.apply_theme_defaults!(new_theme_id)
        redirect_to edit_catalog_path(@catalog, tab: "design"),
                    notice: "Theme '#{CatalogThemes.find(new_theme_id)[:name]}' applied — all business data, products, and services were preserved."
      else
        redirect_to themes_catalogs_path(catalog_id: @catalog.id), alert: @catalog.errors.full_messages.to_sentence
      end
    end

    def qr_code
      target_url = public_catalog_url(@catalog.slug)
      send_qr_response(target_url, filename_base: "#{@catalog.slug}-catalog-qr")
    end

    def plan
      @plans = CatalogPlans.all
      @current_plan = @catalog.plan_config
      @pending_payment = @catalog.payments.pending.recent_first.first
      @paid_payments = @catalog.payments.paid.recent_first.limit(10)
    end

    # Server-side price computation ONLY — never trusts client amount_paise.
    # Marks payment paid & upgrades plan ONLY via HMAC-verified gateway webhook.
    def checkout
      target_key = params[:plan_key].to_s
      unless CatalogPlans.valid?(target_key)
        redirect_to plan_catalog_path(@catalog), alert: "Please select a valid catalog plan."
        return
      end

      method = params[:payment_method].to_s
      method = "upi" unless Payment::ALLOWED_METHODS.include?(method)

      target_plan = CatalogPlans.find(target_key)
      amount_paise = CatalogPlans.price_paise_for(target_key)
      configured_days = CatalogPlans.billing_period_days
      period_days_val = configured_days || Payment::DEFAULT_PERIOD_DAYS

      payment = @catalog.payments.create!(
        user: current_user,
        amount_paise: amount_paise,
        currency: Payment::DEFAULT_CURRENCY,
        payment_method: method,
        gateway: "razorpay",
        gateway_order_id: "cat_order_#{SecureRandom.hex(10)}",
        status: :pending,
        period_days: period_days_val,
        metadata: {
          "target_plan_key" => target_plan[:key],
          "product_limit" => target_plan[:product_limit],
          "service_limit" => target_plan[:service_limit],
          "counting_mode" => CatalogPlans::COUNTING_MODE.to_s,
          "flexible_billing" => configured_days.nil?,
          "auto_renew" => false
        }
      )

      redirect_to plan_catalog_path(@catalog),
                  notice: "Order #{payment.gateway_order_id} created for #{target_plan[:name]} (#{payment.formatted_amount}). Awaiting verified payment confirmation."
    end

    def remove_logo
      @catalog.logo.purge_later if @catalog.logo.attached?
      redirect_to edit_catalog_path(@catalog, tab: "profile"), notice: "Logo removed."
    end

    def remove_banner
      @catalog.banner.purge_later if @catalog.banner.attached?
      redirect_to edit_catalog_path(@catalog, tab: "profile"), notice: "Banner image removed."
    end

    def remove_background_image
      @catalog.background_image.purge_later if @catalog.background_image.attached?
      redirect_to edit_catalog_path(@catalog, tab: "design"), notice: "Background image removed."
    end

    def remove_gallery_image
      att = @catalog.gallery_images.attachments.find(params[:attachment_id])
      att.purge_later
      redirect_to edit_catalog_path(@catalog, tab: "profile"), notice: "Gallery image removed."
    end

    private

    def set_catalog
      @catalog = current_user.catalogs.not_archived.find(params[:id])
    end

    def valid_theme_param
      candidate = params[:theme].to_s
      CatalogThemes.valid?(candidate) ? candidate : nil
    end

    def send_qr_response(url, filename_base:)
      disposition = ActiveModel::Type::Boolean.new.cast(params[:download]) ? "attachment" : "inline"
      respond_to do |format|
        format.png do
          png = QrCodeGenerator.to_png(url, module_size: 10)
          send_data png, filename: "#{filename_base}.png", type: "image/png", disposition: "attachment"
        end
        format.any do
          svg = QrCodeGenerator.to_svg(url, module_size: 6)
          send_data svg, filename: "#{filename_base}.svg", type: "image/svg+xml", disposition: disposition
        end
      end
    end

    def catalog_params
      params.require(:catalog).permit(
        :business_name,
        :tagline,
        :slug,
        :business_category,
        :short_intro,
        :detailed_description,
        :mission_vision,
        :objectives,
        :established_year,
        :address,
        :maps_url,
        :phone,
        :whatsapp,
        :email,
        :website,
        :business_hours,
        :theme_preset,
        :logo,
        :banner,
        :background_image,
        gallery_images: [],
        social_links: Catalog::ALLOWED_SOCIAL_KEYS,
        visibility_flags: Catalog::DEFAULT_VISIBILITY_FLAGS.keys,
        customization: [
          :bg_color, :surface_color, :section_alt_bg, :text_color, :heading_color,
          :button_color, :border_color, :primary_color, :accent_color,
          :heading_font, :body_font, :font_size, :heading_weight,
          :product_view, :service_view, :card_style, :header_style, :footer_style,
          :border_radius, :grid_columns, :spacing, :gradient,
          :bg_position, :bg_size, :bg_attachment, :bg_overlay_opacity,
          :section_order, { section_order: [] },
          { image_settings: Catalog::IMAGE_SLOTS.index_with { %i[fit pos_x pos_y aspect width_pct height_px zoom] } }
        ]
      )
    end
  end
end
