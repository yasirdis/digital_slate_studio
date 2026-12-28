# frozen_string_literal: true

class Enquiry < ApplicationRecord
  enum :enquiry_type, { custom_solution: 0, feature_request: 1, contact: 2 }, default: :custom_solution
  enum :status, { open: 0, reviewed: 1, closed: 2 }, default: :open

  ENQUIRY_TYPE_LABELS = {
    "custom_solution" => "Custom Solution / Customization",
    "feature_request" => "Suggest a New Feature",
    "contact" => "General Contact / Support"
  }.freeze

  normalizes :name, with: ->(v) { v.to_s.strip }
  normalizes :contact_info, with: ->(v) { v.to_s.strip }
  normalizes :business_type, with: ->(v) { v.to_s.strip.presence }
  normalizes :subject, with: ->(v) { v.to_s.strip.presence }
  normalizes :message, with: ->(v) { v.to_s.strip }

  validates :name, presence: true, length: { maximum: 120 }
  validates :contact_info, presence: true, length: { maximum: 160 }
  validates :business_type, length: { maximum: 100 }, allow_blank: true
  validates :subject, length: { maximum: 160 }, allow_blank: true
  validates :message, presence: true, length: { minimum: 10, maximum: 2000 }
  validates :enquiry_type, inclusion: { in: enquiry_types.keys }
end
