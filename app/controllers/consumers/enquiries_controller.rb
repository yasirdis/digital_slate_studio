# frozen_string_literal: true

module Consumers
  class EnquiriesController < BaseController
    def create
      @enquiry = Enquiry.new(enquiry_params)

      if @enquiry.save
        redirect_to root_path(anchor: "custom-solutions"),
                    notice: "Thank you, #{@enquiry.name}! Your request has been received — we'll review your requirements shortly."
      else
        redirect_to root_path(anchor: "custom-solutions"),
                    alert: @enquiry.errors.full_messages.to_sentence
      end
    end

    private

    def enquiry_params
      params.require(:enquiry).permit(:enquiry_type, :name, :contact_info, :business_type, :subject, :message)
    end
  end
end
