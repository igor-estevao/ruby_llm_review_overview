require "test_helper"

class ReviewTest < ActiveSupport::TestCase
  test "with_body returns reviews with content" do
    product = Product.create!(name: "Travel Backpack")
    product.reviews.create!(body: "Useful for commuting.")

    assert_equal [ "Useful for commuting." ], product.reviews.with_body.pluck(:body)
  end

  test "requires body" do
    product = Product.create!(name: "Travel Backpack")

    assert_not product.reviews.build(body: "").valid?
  end
end
