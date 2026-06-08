class ProductReviewSummary < ApplicationRecord
  LANGUAGES = {
    english: "English",
    portuguese: "Brazilian Portuguese (pt-BR)",
    spanish: "Spanish"
  }.freeze

  LOCALES = {
    english: "en",
    portuguese: "pt-BR",
    spanish: "es"
  }.freeze

  belongs_to :product
  belongs_to :base_summary, class_name: "ProductReviewSummary", optional: true
  has_many :translations, class_name: "ProductReviewSummary", foreign_key: :base_summary_id, dependent: :nullify,
    inverse_of: :base_summary

  enum :language, LANGUAGES.keys.index_with(&:to_s)
  enum :generation_mode, {
    summarized_from_reviews: "summarized_from_reviews",
    translated_from_summary: "translated_from_summary"
  }

  validates :language, :generation_mode, :body, :input_digest, presence: true
  validates :language, uniqueness: { scope: :product_id }

  def self.language_label(language)
    LANGUAGES.fetch(language.to_sym)
  end

  def self.locale(language)
    LOCALES.fetch(language.to_sym)
  end
end
