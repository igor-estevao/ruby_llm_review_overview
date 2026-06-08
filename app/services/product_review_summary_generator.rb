class ProductReviewSummaryGenerator
  DEFAULT_LIMIT = 10
  DEFAULT_MODEL = "llama3.2"
  DEFAULT_PROVIDER = :ollama
  DEFAULT_LANGUAGE = :english
  PROMPT_PATH = Rails.root.join("app/prompts/product_review_summary/instructions.md")

  def self.call(...)
    new(...).call
  end

  def initialize(product, language: DEFAULT_LANGUAGE, limit: DEFAULT_LIMIT, model: ENV.fetch("OLLAMA_SUMMARY_MODEL", DEFAULT_MODEL), provider: DEFAULT_PROVIDER)
    @product = product
    @language = language.to_sym
    @limit = limit
    @model = model
    @provider = provider
  end

  def call
    raise ArgumentError, "Unsupported language: #{language}" unless ProductReviewSummary.languages.key?(language.to_s)

    return insufficient_history_summary unless source_reviews.any?
    return existing_summary if existing_summary&.input_digest == input_digest

    response = chat.ask(prompt)
    body = response.content.to_s.strip

    product.review_summaries.find_or_initialize_by(language: language).tap do |summary|
      summary.update!(
        base_summary: nil,
        generation_mode: :summarized_from_reviews,
        body: body,
        input_digest: input_digest,
        model: model,
        provider: provider.to_s,
        metadata: metadata
      )
    end
  end

  private

  attr_reader :product, :language, :limit, :model, :provider

  def source_reviews
    @source_reviews ||= product.reviews
      .with_body
      .order(created_at: :desc)
      .limit(limit)
      .to_a
      .reverse
  end

  def prompt
    <<~PROMPT
      #{instructions}

      Output language:
      #{language_label}

      Output locale:
      #{locale}

      Product terminology guidance:
      #{glossary}

      Product:
      #{product.name}

      Reviews, oldest to newest:
      #{formatted_reviews}
    PROMPT
  end

  def instructions
    PROMPT_PATH.read
  end

  def formatted_reviews
    source_reviews.map.with_index(1) do |review, index|
      "#{index}. #{review.body}"
    end.join("\n")
  end

  def existing_summary
    @existing_summary ||= product.review_summaries.find_by(language: language)
  end

  def input_digest
    @input_digest ||= Digest::SHA256.hexdigest(
      {
        instructions: instructions,
        language: language,
        locale: locale,
        model: model,
        provider: provider,
        reviews: source_reviews.map { |review| [ review.id, review.updated_at&.iso8601, review.body ] }
      }.to_json
    )
  end

  def metadata
    {
      review_ids: source_reviews.map(&:id),
      review_count: source_reviews.size,
      language_label: language_label,
      locale: locale
    }
  end

  def language_label
    ProductReviewSummary.language_label(language)
  end

  def locale
    ProductReviewSummary.locale(language)
  end

  def glossary
    case language
    when :portuguese
      <<~TEXT
        backpack = mochila
        laptop sleeve = compartimento para notebook
        zippers = zíperes
        side pocket = bolso lateral
        water bottle = garrafa de água
        bulky = volumosa
        internal organization = organização interna
        good value = bom custo-benefício
      TEXT
    when :spanish
      <<~TEXT
        backpack = mochila
        laptop sleeve = compartimento para portátil
        zippers = cremalleras
        side pocket = bolsillo lateral
        water bottle = botella de agua
        bulky = voluminosa
        internal organization = organización interna
        good value = buena relación calidad-precio
      TEXT
    else
      "No glossary needed."
    end
  end

  def chat
    RubyLLM.chat(model: model, provider: provider)
  end

  def insufficient_history_summary
    product.review_summaries.find_or_initialize_by(language: language).tap do |summary|
      summary.update!(
        base_summary: nil,
        generation_mode: :summarized_from_reviews,
        body: "There is not enough recent review history to summarize this product.",
        input_digest: input_digest,
        model: model,
        provider: provider.to_s,
        metadata: metadata
      )
    end
  end
end
