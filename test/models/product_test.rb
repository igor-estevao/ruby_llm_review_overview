require "test_helper"

class ProductTest < ActiveSupport::TestCase
  test "has reviews" do
    product = Product.create!(name: "Travel Backpack")
    product.reviews.create!(body: "Comfortable and sturdy.")

    assert_equal 1, product.reviews.count
  end
end
