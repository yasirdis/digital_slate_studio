module Consumers
  class VisitingCardsController < BaseController
    before_action :require_authentication!, except: %i[themes]
    before_action :set_visiting_card, only: %i[edit update destroy preview vcard apply_theme remove_logo remove_profile_picture remove_social_link_icon renew checkout]

    def index
      @visiting_cards = current_user.visiting_cards.not_archived.order(updated_at: :desc)
      @primary_card = @visiting_cards.first
    end

    def themes
      @user_cards = logged_in? ? current_user.visiting_cards.not_archived.order(updated_at: :desc) : VisitingCard.none

      if params[:card_id].present?
        require_authentication!
        return if performed?

        @edit_card = current_user.visiting_cards.not_archived.find(params[:card_id])
      end

      @selected_theme_id = valid_theme_param || @edit_card&.theme_preset || "slate"
    end

    # Switches ONLY theme presentation (preset & theme colors) on an existing card,
    # preserving all saved details, contact info, lists, attachments, social links & flags.
    def apply_theme
      new_theme_id = valid_theme_param
      unless new_theme_id
        redirect_to themes_path(card_id: @visiting_card.id), alert: "Please select a valid theme."
        return
      end

      theme = VisitingCardThemes.find(new_theme_id)
      if @visiting_card.update(theme_preset: theme[:id], primary_color: theme[:primary], accent_color: theme[:accent])
        redirect_to edit_visiting_card_path(@visiting_card),
                    notice: "Theme '#{theme[:name]}' applied — all your existing card details have been preserved."
      else
        redirect_to themes_path(card_id: @visiting_card.id),
                    alert: @visiting_card.errors.full_messages.to_sentence
      end
    end

    def new
      selected_id = valid_theme_param || "slate"
      theme = VisitingCardThemes.find(selected_id)
      @start_on_form = (params[:step] == "form" || params[:theme].present?)

      @visiting_card = current_user.visiting_cards.build(
        business_name: current_user.name,
        email: current_user.email,
        phone: current_user.phone,
        primary_color: theme[:primary],
        accent_color: theme[:accent],
        theme_preset: theme[:id],
        feature_flags: VisitingCard::DEFAULT_FEATURE_FLAGS.dup
      )
    end

    def create
      @visiting_card = current_user.visiting_cards.build(visiting_card_params)
      @visiting_card.status = :draft

      if @visiting_card.save
        redirect_to edit_visiting_card_path(@visiting_card), notice: "Card saved! Preview it free or renew for ₹20/mo to go live."
      else
        @start_on_form = true
        flash.now[:alert] = @visiting_card.errors.full_messages.to_sentence
        render :new, status: :unprocessable_entity
      end
    end

    def edit
      if (new_theme_id = valid_theme_param)
        theme = VisitingCardThemes.find(new_theme_id)
        @visiting_card.theme_preset = theme[:id]
        @visiting_card.primary_color = theme[:primary]
        @visiting_card.accent_color = theme[:accent]
        flash.now[:notice] = "Theme '#{theme[:name]}' applied in preview — click Save Card Changes to keep it."
      end
    end

    def update
      if @visiting_card.update(visiting_card_params)
        redirect_to edit_visiting_card_path(@visiting_card), notice: "Visiting card updated."
      else
        flash.now[:alert] = @visiting_card.errors.full_messages.to_sentence
        render :edit, status: :unprocessable_entity
      end
    end

    # Soft delete only — never hard DELETE cards or payment records.
    def destroy
      @visiting_card.archive!
      redirect_to visiting_cards_path, notice: "Card archived."
    end

    # Standalone Preview-Only View (no "Open Editor" button inside preview).
    def preview
    end

    def vcard
      send_data @visiting_card.to_vcard,
                filename: "#{@visiting_card.slug}.vcf",
                type: "text/vcard; charset=utf-8",
                disposition: "attachment"
    end

    def remove_logo
      @visiting_card.logo.purge_later if @visiting_card.logo.attached?
      redirect_to edit_visiting_card_path(@visiting_card), notice: "Logo removed — showing initials."
    end

    def remove_profile_picture
      @visiting_card.profile_picture.purge_later if @visiting_card.profile_picture.attached?
      redirect_to edit_visiting_card_path(@visiting_card), notice: "Profile picture removed — showing fallback."
    end

    def remove_social_link_icon
      link = @visiting_card.social_links.find(params[:link_id])
      link.custom_icon.purge_later if link.custom_icon.attached?
      redirect_to edit_visiting_card_path(@visiting_card), notice: "Custom link icon removed."
    end

    def renew
      @amount_paise = Payment.server_amount_paise_for(@visiting_card)
      @pending_payment = @visiting_card.payments.pending.recent_first.first
    end

    # Always computes amount_paise server-side (2000 paise = ₹20).
    # Marks payment as paid only after HMAC-verified gateway webhook callback.
    def checkout
      method = params[:payment_method].to_s
      method = "upi" unless Payment::ALLOWED_METHODS.include?(method)

      payment = @visiting_card.payments.create!(
        user: current_user,
        amount_paise: Payment.server_amount_paise_for(@visiting_card),
        currency: Payment::DEFAULT_CURRENCY,
        payment_method: method,
        gateway: "razorpay",
        gateway_order_id: "order_#{SecureRandom.hex(10)}",
        status: :pending,
        period_days: Payment::DEFAULT_PERIOD_DAYS,
        metadata: {
          "billing_type" => "manual_one_time",
          "auto_renew" => false
        }
      )

      redirect_to renew_visiting_card_path(@visiting_card),
                  notice: "Checkout order #{payment.gateway_order_id} created for #{payment.formatted_amount} (one-time, no auto-renewal). Awaiting verified payment confirmation."
    end

    private

    def set_visiting_card
      @visiting_card = current_user.visiting_cards.not_archived.find(params[:id])
    end

    def valid_theme_param
      candidate = params[:theme].to_s
      VisitingCardThemes.valid?(candidate) ? candidate : nil
    end

    def visiting_card_params
      params.require(:visiting_card).permit(
        :business_name,
        :full_name,
        :card_type,
        :tagline,
        :slug,
        :designation,
        :professional_title,
        :bio,
        :about_me,
        :languages,
        :business_description,
        :business_category,
        :business_website,
        :established_year,
        :business_hours,
        :registration_number,
        :gst_number,
        :phone,
        :secondary_phone,
        :whatsapp,
        :email,
        :secondary_email,
        :address,
        :maps_url,
        :primary_color,
        :accent_color,
        :theme_preset,
        :logo,
        :logo_shape,
        :profile_picture,
        :profile_mode,
        :selected_avatar_id,
        services: [],
        products: [],
        feature_flags: VisitingCard::DEFAULT_FEATURE_FLAGS.keys,
        social_links_attributes: %i[id link_kind platform label url icon_key position is_active custom_icon _destroy]
      )
    end
  end
end
