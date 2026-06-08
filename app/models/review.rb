class Review < ApplicationRecord
  belongs_to :reviewable, polymorphic: true

  scope :with_body, -> { where.not(body: [ nil, "" ]) }

  validates :body, presence: true
end
