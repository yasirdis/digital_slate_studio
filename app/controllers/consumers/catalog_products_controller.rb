module Consumers
  class CatalogProductsController < BaseController
    before_action :require_authentication!
    before_action :set_catalog
    before_action :set_product, only: %i[edit update destroy qr_code remove_image move]

    def new
      unless @catalog.can_add_product?
        redirect_to plan_catalog_path(@catalog),
                    alert: "You've reached the product limit (#{@catalog.product_limit}) for the #{@catalog.plan_config[:name]} plan. Upgrade to add more products."
        return
      end

      @product = @catalog.catalog_products.build(
        position: @catalog.active_products_count,
        field_visibility: CatalogProduct::DEFAULT_FIELD_VISIBILITY.dup,
        has_detail_page: true
      )
    end

    def create
      @product = @catalog.catalog_products.build(product_params)
      @product.position = @catalog.active_products_count if @product.position.to_i.zero?

      if @product.save
        redirect_to catalog_path(@catalog, anchor: "products-panel"),
                    notice: "Product '#{@product.name}' added to your catalog."
      else
        flash.now[:alert] = @product.errors.full_messages.to_sentence
        render :new, status: :unprocessable_entity
      end
    end

    def edit
    end

    def update
      attrs = product_params
      new_images = attrs.delete(:images)

      if @product.update(attrs)
        if new_images.present?
          Array(new_images).reject(&:blank?).each { |f| @product.images.attach(f) }
          unless @product.valid?
            flash.now[:alert] = @product.errors.full_messages.to_sentence
            render :edit, status: :unprocessable_entity
            return
          end
        end
        redirect_to catalog_path(@catalog, anchor: "products-panel"),
                    notice: "Product '#{@product.name}' updated."
      else
        flash.now[:alert] = @product.errors.full_messages.to_sentence
        render :edit, status: :unprocessable_entity
      end
    end

    def destroy
      @product.archive!
      redirect_to catalog_path(@catalog, anchor: "products-panel"), notice: "Product removed from catalog."
    end

    def qr_code
      url = public_catalog_product_url(@catalog.slug, @product.slug)
      disposition = ActiveModel::Type::Boolean.new.cast(params[:download]) ? "attachment" : "inline"
      respond_to do |format|
        format.png do
          send_data QrCodeGenerator.to_png(url, module_size: 10),
                    filename: "#{@catalog.slug}-#{@product.slug}-qr.png",
                    type: "image/png",
                    disposition: "attachment"
        end
        format.any do
          send_data QrCodeGenerator.to_svg(url, module_size: 6),
                    filename: "#{@catalog.slug}-#{@product.slug}-qr.svg",
                    type: "image/svg+xml",
                    disposition: disposition
        end
      end
    end

    def remove_image
      att = @product.images.attachments.find(params[:attachment_id])
      att.purge_later
      redirect_to edit_catalog_product_path(@catalog, @product), notice: "Product image removed."
    end

    def move
      direction = params[:direction].to_s
      siblings = @catalog.catalog_products.not_archived.order(:position, :id).to_a
      idx = siblings.index(@product)
      if idx
        target_idx = direction == "up" ? idx - 1 : idx + 1
        if target_idx.between?(0, siblings.size - 1)
          siblings[idx], siblings[target_idx] = siblings[target_idx], siblings[idx]
          siblings.each_with_index { |p, i| p.update_column(:position, i) }
        end
      end
      redirect_to catalog_path(@catalog, anchor: "products-panel")
    end

    private

    def set_catalog
      @catalog = current_user.catalogs.not_archived.find(params[:catalog_id])
    end

    def set_product
      @product = @catalog.catalog_products.not_archived.find(params[:id])
    end

    def product_params
      params.require(:catalog_product).permit(
        :name,
        :slug,
        :short_description,
        :detailed_description,
        :price_rupees,
        :discounted_price_rupees,
        :category,
        :sku,
        :brand,
        :availability,
        :additional_info,
        :specifications_text,
        :features_text,
        :featured,
        :has_detail_page,
        :status,
        images: [],
        field_visibility: CatalogProduct::DEFAULT_FIELD_VISIBILITY.keys
      )
    end
  end
end
