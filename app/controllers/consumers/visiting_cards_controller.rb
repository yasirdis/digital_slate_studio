module Consumers
  class VisitingCardsController < BaseController
    before_action :require_authentication!
    before_action :set_visiting_card, only: %i[edit update destroy preview vcard remove_logo renew checkout]

    def new
      @visiting_card = current_user.visiting_cards.build(
        business_name: current_user.name,
        email: current_user.email,
        phone: current_user.phone,
        primary_color: "#0F172A",
        accent_color: "#2563EB",
        theme_preset: "slate",
        feature_flags: VisitingCard::DEFAULT_FEATURE_FLAGS.dup
      )
    end

    def create
      @visiting_card = current_user.visiting_cards.build(visiting_card_params)
      @visiting_card.status = :draft

      if @visiting_card.save
        redirect_to edit_visiting_card_path(@visiting_card), notice: "Card saved! Preview it free or renew for ₹20/mo to go live."
      else
        flash.now[:alert] = @visiting_card.errors.full_messages.to_sentence
        render :new, status: :unprocessable_entity
      end
    end

    def edit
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
      redirect_to dashboard_path, notice: "Card archived."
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

    def visiting_card_params
      params.require(:visiting_card).permit(
        :business_name,
        :tagline,
        :slug,
        :phone,
        :whatsapp,
        :email,
        :address,
        :maps_url,
        :primary_color,
        :accent_color,
        :theme_preset,
        :logo,
        feature_flags: VisitingCard::DEFAULT_FEATURE_FLAGS.keys
      )
    end
  end
end
