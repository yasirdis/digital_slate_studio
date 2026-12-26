module Consumers
  class DashboardController < BaseController
    before_action :require_authentication!

    def show
      @visiting_cards = current_user.visiting_cards.not_archived.order(updated_at: :desc)
      @primary_card = @visiting_cards.first
      @recent_payments = current_user.payments.not_archived.recent_first.limit(5)
    end
  end
end
