module Consumers
  class CatalogServicesController < BaseController
    before_action :require_authentication!
    before_action :set_catalog
    before_action :set_service, only: %i[edit update destroy qr_code remove_image move]

    def new
      unless @catalog.can_add_service?
        redirect_to plan_catalog_path(@catalog),
                    alert: "You've reached the service limit (#{@catalog.service_limit}) for the #{@catalog.plan_config[:name]} plan. Upgrade to add more services."
        return
      end

      @service = @catalog.catalog_services.build(
        position: @catalog.active_services_count,
        field_visibility: CatalogService::DEFAULT_FIELD_VISIBILITY.dup,
        has_detail_page: true
      )
    end

    def create
      @service = @catalog.catalog_services.build(service_params)
      @service.position = @catalog.active_services_count if @service.position.to_i.zero?

      if @service.save
        redirect_to catalog_path(@catalog, anchor: "services-panel"),
                    notice: "Service '#{@service.name}' added to your catalog."
      else
        flash.now[:alert] = @service.errors.full_messages.to_sentence
        render :new, status: :unprocessable_entity
      end
    end

    def edit
    end

    def update
      attrs = service_params
      new_images = attrs.delete(:images)

      if @service.update(attrs)
        if new_images.present?
          Array(new_images).reject(&:blank?).each { |f| @service.images.attach(f) }
          unless @service.valid?
            flash.now[:alert] = @service.errors.full_messages.to_sentence
            render :edit, status: :unprocessable_entity
            return
          end
        end
        redirect_to catalog_path(@catalog, anchor: "services-panel"),
                    notice: "Service '#{@service.name}' updated."
      else
        flash.now[:alert] = @service.errors.full_messages.to_sentence
        render :edit, status: :unprocessable_entity
      end
    end

    def destroy
      @service.archive!
      redirect_to catalog_path(@catalog, anchor: "services-panel"), notice: "Service removed from catalog."
    end

    def qr_code
      url = public_catalog_service_url(@catalog.slug, @service.slug)
      disposition = ActiveModel::Type::Boolean.new.cast(params[:download]) ? "attachment" : "inline"
      respond_to do |format|
        format.png do
          send_data QrCodeGenerator.to_png(url, module_size: 10),
                    filename: "#{@catalog.slug}-#{@service.slug}-qr.png",
                    type: "image/png",
                    disposition: "attachment"
        end
        format.any do
          send_data QrCodeGenerator.to_svg(url, module_size: 6),
                    filename: "#{@catalog.slug}-#{@service.slug}-qr.svg",
                    type: "image/svg+xml",
                    disposition: disposition
        end
      end
    end

    def remove_image
      att = @service.images.attachments.find(params[:attachment_id])
      att.purge_later
      redirect_to edit_catalog_service_path(@catalog, @service), notice: "Service image removed."
    end

    def move
      direction = params[:direction].to_s
      siblings = @catalog.catalog_services.not_archived.order(:position, :id).to_a
      idx = siblings.index(@service)
      if idx
        target_idx = direction == "up" ? idx - 1 : idx + 1
        if target_idx.between?(0, siblings.size - 1)
          siblings[idx], siblings[target_idx] = siblings[target_idx], siblings[idx]
          siblings.each_with_index { |s, i| s.update_column(:position, i) }
        end
      end
      redirect_to catalog_path(@catalog, anchor: "services-panel")
    end

    private

    def set_catalog
      @catalog = current_user.catalogs.not_archived.find(params[:catalog_id])
    end

    def set_service
      @service = @catalog.catalog_services.not_archived.find(params[:id])
    end

    def service_params
      params.require(:catalog_service).permit(
        :name,
        :slug,
        :short_description,
        :detailed_description,
        :price_rupees,
        :price_label,
        :category,
        :duration,
        :features_text,
        :additional_info,
        :featured,
        :has_detail_page,
        :status,
        images: [],
        field_visibility: CatalogService::DEFAULT_FIELD_VISIBILITY.keys
      )
    end
  end
end
