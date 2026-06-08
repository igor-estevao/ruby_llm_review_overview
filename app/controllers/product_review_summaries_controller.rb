class ProductReviewSummariesController < ApplicationController
  def create
    @product = Product.find(params[:product_id])
    GenerateProductReviewSummariesJob.perform_later(@product)
    redirect_to @product, notice: "Summary generation queued. Refresh this page in a moment to see the result."
  rescue => error
    redirect_to(@product || products_path, alert: "Could not queue summary generation: #{error.message}")
  end
end
