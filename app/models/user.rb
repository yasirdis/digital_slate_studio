require "digest"

class User < ApplicationRecord
  PASSWORD_RESET_EXPIRY = 2.hours

  has_secure_password

  enum :role, { customer: 0, support: 1, admin: 2 }, default: :customer

  has_many :visiting_cards, dependent: :restrict_with_exception
  has_many :catalogs, dependent: :restrict_with_exception
  has_many :payments, dependent: :restrict_with_exception

  scope :not_archived, -> { where(archived_at: nil) }

  normalizes :email, with: ->(e) { e.to_s.strip.downcase }
  normalizes :name, with: ->(n) { n.to_s.strip }
  normalizes :phone, with: ->(p) { p.to_s.strip.presence }

  validates :name, presence: true, length: { maximum: 120 }
  validates :email, presence: true,
                    uniqueness: { case_sensitive: false },
                    format: { with: URI::MailTo::EMAIL_REGEXP },
                    length: { maximum: 160 }
  validates :phone, length: { maximum: 24 }, allow_blank: true
  validates :password, length: { minimum: 8, maximum: 72 }, allow_nil: true

  # Generates a cryptographically random reset token, stores only its SHA-256 digest,
  # and returns the raw token for inclusion in the password reset email.
  def generate_password_reset_token!
    raw_token = SecureRandom.urlsafe_base64(32)
    update!(
      reset_password_token: self.class.digest_token(raw_token),
      reset_password_sent_at: Time.current
    )
    raw_token
  end

  def password_reset_expired?
    reset_password_sent_at.blank? || reset_password_sent_at < PASSWORD_RESET_EXPIRY.ago
  end

  def clear_password_reset_token!
    update!(reset_password_token: nil, reset_password_sent_at: nil)
  end

  def archive!
    update!(archived_at: Time.current)
  end

  def self.find_by_password_reset_token(raw_token)
    return nil if raw_token.blank?

    user = not_archived.find_by(reset_password_token: digest_token(raw_token))
    return nil if user.nil? || user.password_reset_expired?

    user
  end

  def self.find_by_identifier(identifier)
    normalized = identifier.to_s.strip.downcase
    return nil if normalized.blank?

    user = not_archived.find_by(email: normalized)
    return user if user

    digits = identifier.to_s.gsub(/\D/, "")
    return nil if digits.length < 10

    not_archived.where("regexp_replace(COALESCE(phone, ''), '\\D', '', 'g') = ?", digits).first
  end

  def self.digest_token(raw_token)
    Digest::SHA256.hexdigest(raw_token.to_s)
  end
end
