module Consumers
  class DashboardController < BaseController
    before_action :require_authentication!

    def show
      @products = PlatformProducts.all
      @live_products = PlatformProducts.live
      @coming_soon_products = PlatformProducts.coming_soon

      user_cards = current_user.visiting_cards.not_archived
      @visiting_cards_count = user_cards.count
      @active_cards_count = user_cards.select(&:live?).size

      user_catalogs = current_user.catalogs.not_archived
      @catalogs_count = user_catalogs.count
      @active_catalogs_count = user_catalogs.select(&:live?).size
      @recent_payments_count = current_user.payments.not_archived.count
    end
  end
end
