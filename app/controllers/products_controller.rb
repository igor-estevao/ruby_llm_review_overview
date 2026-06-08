class ProductsController < ApplicationController
  def index
    @products = Product.includes(:reviews, :review_summaries).order(:name)
  end

  def show
    @product = Product.includes(:reviews, :review_summaries).find(params[:id])
    @reviews = @product.reviews.order(created_at: :desc)
    @summaries = @product.review_summaries.order(:language)
    @review = @product.reviews.build
  end
end
