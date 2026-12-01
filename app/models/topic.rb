class Topic < ApplicationRecord
  has_many :posts, dependent: :restrict_with_error
  before_validation :normalize_title

  validates :title, presence: true, length: { in: 3..80 }, uniqueness: { case_sensitive: false }
  validates :description, length: { maximum: 500 }

  private

  def normalize_title
    self.title = title.to_s.strip
  end
end
