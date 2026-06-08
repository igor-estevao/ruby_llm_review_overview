class Product < ApplicationRecord
  has_many :reviews, as: :reviewable, dependent: :destroy
  has_many :review_summaries, class_name: "ProductReviewSummary", dependent: :destroy
end
