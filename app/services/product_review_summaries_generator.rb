class ProductReviewSummariesGenerator
  LANGUAGES = %i[english portuguese spanish].freeze

  def self.call(...)
    new(...).call
  end

  def initialize(product, model: ProductReviewSummaryGenerator::DEFAULT_MODEL)
    @product = product
    @model = model
  end

  def call
    english = ProductReviewSummaryGenerator.call(product, language: :english, model: model)

    {
      english: english,
      portuguese: ProductReviewSummaryTranslator.call(product, base_summary: english, language: :portuguese, model: model),
      spanish: ProductReviewSummaryTranslator.call(product, base_summary: english, language: :spanish, model: model)
    }
  end

  private

  attr_reader :product, :model
end
