class GenerateProductReviewSummariesJob < ApplicationJob
  queue_as :default

  def perform(product)
    ProductReviewSummariesGenerator.call(product)
  end
end
