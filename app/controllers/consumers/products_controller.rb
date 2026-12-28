# frozen_string_literal: true

module Consumers
  class ProductsController < BaseController
    def show
      @product = PlatformProducts.find_by_slug(params[:slug])
      return head(:not_found) unless @product

      @price_label = PlatformProducts.configured_price_label(@product)
      @other_products = PlatformProducts.featured_home.reject { |p| p[:key] == @product[:key] }

      if @product[:key] == "visiting_cards"
        @sample_card = VisitingCard.publicly_visible.order(:created_at).first
        @featured_themes = VisitingCardThemes.featured.first(6)
      end

      default_type = @product[:status] == :coming_soon ? :feature_request : :custom_solution
      @enquiry = Enquiry.new(
        enquiry_type: default_type,
        subject: "Enquiry: #{@product[:name]}"
      )
    end
  end
end
