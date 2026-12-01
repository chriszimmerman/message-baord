class User < ApplicationRecord
  has_secure_password

  has_many :posts, dependent: :restrict_with_error
  has_many :comments, dependent: :restrict_with_error

  before_validation :normalize_identity

  validates :username, presence: true, length: { in: 3..30 },
    format: { with: /\A[a-zA-Z0-9_]+\z/, message: "can only contain letters, numbers, and underscores" },
    uniqueness: { case_sensitive: false }
  validates :email, presence: true, format: { with: URI::MailTo::EMAIL_REGEXP },
    uniqueness: { case_sensitive: false }
  validates :password, length: { minimum: 8 }, if: -> { new_record? || password.present? }
  validates :ban_reason, presence: true, length: { maximum: 500 }, if: :banned?

  def banned?
    banned_at.present?
  end

  def ban!(reason)
    update!(banned_at: Time.current, ban_reason: reason.to_s.strip)
  end

  def to_param
    username
  end

  private

  def normalize_identity
    self.username = username.to_s.strip
    self.email = email.to_s.strip.downcase
  end
end
