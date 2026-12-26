module Consumers
  class PagesController < BaseController
    def home
      @sample_card = VisitingCard.publicly_visible.order(:created_at).first
    end
  end
end
