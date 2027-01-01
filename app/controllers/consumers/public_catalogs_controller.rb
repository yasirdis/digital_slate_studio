module Consumers
  class PublicCatalogsController < BaseController
    before_action :set_public_catalog

    def show
      @products = @catalog.public_products
      @services = @catalog.public_services
      @public_url = public_catalog_url(@catalog.slug)
      @is_preview = false
    end

    def product
      @product = @catalog.public_products.find_by(slug: params[:item_slug].to_s.downcase)
      unless @product && @product.has_detail_page?
        render plain: "Product not found.", status: :not_found
        return
      end
      @public_url = public_catalog_url(@catalog.slug)
      @item_url = public_catalog_product_url(@catalog.slug, @product.slug)
      @related_products = @catalog.public_products.where.not(id: @product.id).limit(4)
    end

    def service
      @service = @catalog.public_services.find_by(slug: params[:item_slug].to_s.downcase)
      unless @service && @service.has_detail_page?
        render plain: "Service not found.", status: :not_found
        return
      end
      @public_url = public_catalog_url(@catalog.slug)
      @item_url = public_catalog_service_url(@catalog.slug, @service.slug)
      @related_services = @catalog.public_services.where.not(id: @service.id).limit(4)
    end

    def qr_code
      send_qr(public_catalog_url(@catalog.slug), "#{@catalog.slug}-catalog-qr")
    end

    def product_qr
      product = @catalog.public_products.find_by(slug: params[:item_slug].to_s.downcase)
      unless product && product.has_detail_page?
        render plain: "Product not found.", status: :not_found
        return
      end
      send_qr(public_catalog_product_url(@catalog.slug, product.slug), "#{@catalog.slug}-#{product.slug}-qr")
    end

    def service_qr
      service = @catalog.public_services.find_by(slug: params[:item_slug].to_s.downcase)
      unless service && service.has_detail_page?
        render plain: "Service not found.", status: :not_found
        return
      end
      send_qr(public_catalog_service_url(@catalog.slug, service.slug), "#{@catalog.slug}-#{service.slug}-qr")
    end

    private

    def set_public_catalog
      @catalog = Catalog.publicly_visible.find_by(slug: params[:slug].to_s.downcase)
      return if @catalog

      render plain: "Catalog not found or currently inactive.", status: :not_found
    end

    def send_qr(url, filename_base)
      disposition = ActiveModel::Type::Boolean.new.cast(params[:download]) ? "attachment" : "inline"
      respond_to do |format|
        format.png do
          send_data QrCodeGenerator.to_png(url, module_size: 10),
                    filename: "#{filename_base}.png",
                    type: "image/png",
                    disposition: "attachment"
        end
        format.any do
          send_data QrCodeGenerator.to_svg(url, module_size: 6),
                    filename: "#{filename_base}.svg",
                    type: "image/svg+xml",
                    disposition: disposition
        end
      end
    end
  end
end
