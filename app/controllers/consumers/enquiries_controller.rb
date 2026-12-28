# frozen_string_literal: true

module Consumers
  class EnquiriesController < BaseController
    def create
      @enquiry = Enquiry.new(enquiry_params)
      redirect_target = safe_redirect_target

      if @enquiry.save
        redirect_to redirect_target,
                    notice: "Thank you, #{@enquiry.name}! Your request has been received — we'll review your requirements shortly."
      else
        redirect_to redirect_target,
                    alert: @enquiry.errors.full_messages.to_sentence
      end
    end

    private

    def enquiry_params
      params.require(:enquiry).permit(:enquiry_type, :name, :contact_info, :business_type, :subject, :message)
    end

    # Only redirects back to known internal product pages or the homepage custom-solutions section.
    def safe_redirect_target
      product_slug = params[:product_slug].to_s.strip
      if product_slug.present?
        matched = PlatformProducts.find_by_slug(product_slug)
        return product_path(matched[:slug], anchor: "request-customization") if matched
      end

      root_path(anchor: "custom-solutions")
    end
  end
end
