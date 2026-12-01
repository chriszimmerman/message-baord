class User < ApplicationRecord
  has_secure_password

  before_validation :normalize_identity

  validates :username, presence: true, length: { in: 3..30 },
    format: { with: /\A[a-zA-Z0-9_]+\z/, message: "can only contain letters, numbers, and underscores" },
    uniqueness: { case_sensitive: false }
  validates :email, presence: true, format: { with: URI::MailTo::EMAIL_REGEXP },
    uniqueness: { case_sensitive: false }
  validates :password, length: { minimum: 8 }, if: -> { new_record? || password.present? }

  private

  def normalize_identity
    self.username = username.to_s.strip
    self.email = email.to_s.strip.downcase
  end
end
