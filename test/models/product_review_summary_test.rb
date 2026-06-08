require "test_helper"

class ProductReviewSummaryTest < ActiveSupport::TestCase
  test "allows one summary per product language" do
    product = Product.create!(name: "Travel Backpack")
    product.review_summaries.create!(
      language: :english,
      generation_mode: :summarized_from_reviews,
      body: "Useful and sturdy.",
      input_digest: "digest-one"
    )

    duplicate = product.review_summaries.build(
      language: :english,
      generation_mode: :summarized_from_reviews,
      body: "Another summary.",
      input_digest: "digest-two"
    )

    assert_not duplicate.valid?
  end
end
