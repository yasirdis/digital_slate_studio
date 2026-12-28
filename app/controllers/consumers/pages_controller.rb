# frozen_string_literal: true

module Consumers
  class PagesController < BaseController
    def home
      @sample_card = VisitingCard.publicly_visible.order(:created_at).first
      @products = PlatformProducts.featured_home
      @featured_themes = VisitingCardThemes.featured.first(6)
      @enquiry = Enquiry.new(enquiry_type: :custom_solution)
    end

    def privacy
    end

    def terms
    end

    def careers
      @enquiry = Enquiry.new(enquiry_type: :contact, subject: "Careers / Collaboration")
    end
  end
end
