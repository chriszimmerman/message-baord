class Post < ApplicationRecord
  belongs_to :topic
  belongs_to :user
  has_many :comments, dependent: :restrict_with_error

  validates :body, presence: true, length: { maximum: 5_000 }
end
