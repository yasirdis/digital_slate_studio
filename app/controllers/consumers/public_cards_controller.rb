module Consumers
  class PublicCardsController < BaseController
    def show
      @visiting_card = VisitingCard.publicly_visible.find_by(slug: params[:slug].to_s.downcase)
      return if @visiting_card

      render plain: "Visiting card not found or currently inactive.", status: :not_found
    end

    def vcard
      @visiting_card = VisitingCard.publicly_visible.find_by(slug: params[:slug].to_s.downcase)
      unless @visiting_card
        render plain: "Visiting card not found.", status: :not_found
        return
      end

      send_data @visiting_card.to_vcard,
                filename: "#{@visiting_card.slug}.vcf",
                type: "text/vcard; charset=utf-8",
                disposition: "attachment"
    end
  end
end
