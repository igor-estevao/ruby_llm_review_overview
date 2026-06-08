class ReviewsController < ApplicationController
  before_action :set_product

  def create
    @product.reviews.create!(review_params)
    redirect_to @product, notice: "Review added."
  rescue ActiveRecord::RecordInvalid => error
    redirect_to @product, alert: error.record.errors.full_messages.to_sentence
  end

  def destroy
    @product.reviews.find(params[:id]).destroy!
    redirect_to @product, notice: "Review deleted."
  end

  private

  def set_product
    @product = Product.find(params[:product_id])
  end

  def review_params
    params.require(:review).permit(:body)
  end
end
