class ProductReviewSummaryTranslator
  DEFAULT_MODEL = "llama3.2"
  DEFAULT_PROVIDER = :ollama

  def self.call(...)
    new(...).call
  end

  def initialize(product, base_summary:, language:, model: ENV.fetch("OLLAMA_SUMMARY_MODEL", DEFAULT_MODEL), provider: DEFAULT_PROVIDER)
    @product = product
    @base_summary = base_summary
    @language = language.to_sym
    @model = model
    @provider = provider
  end

  def call
    raise ArgumentError, "Unsupported language: #{language}" unless ProductReviewSummary.languages.key?(language.to_s)
    raise ArgumentError, "Base summary must belong to product" unless base_summary.product_id == product.id

    return existing_summary if existing_summary&.input_digest == input_digest

    response = chat.ask(prompt)
    body = response.content.to_s.strip

    product.review_summaries.find_or_initialize_by(language: language).tap do |summary|
      summary.update!(
        base_summary: base_summary,
        generation_mode: :translated_from_summary,
        body: body,
        input_digest: input_digest,
        model: model,
        provider: provider.to_s,
        metadata: metadata
      )
    end
  end

  private

  attr_reader :product, :base_summary, :language, :model, :provider

  def prompt
    <<~PROMPT
      Translate the product review summary below into natural #{language_label} for a marketplace product page.
      Target locale: #{locale}.
      Return only the translated paragraph.
      Do not add headings, labels, bullets, markdown, commentary, or new facts.
      Preserve the meaning, tone, and level of detail.
      Keep the product name exactly as written: #{product.name}.
      Use natural product-review wording, not literal word-by-word translation.
      Follow this glossary for product terms:
      #{glossary}

      Product:
      #{product.name}

      Source language:
      #{ProductReviewSummary.language_label(base_summary.language)}

      Target language:
      #{language_label}

      Target locale:
      #{locale}

      Summary:
      #{base_summary.body}
    PROMPT
  end

  def existing_summary
    @existing_summary ||= product.review_summaries.find_by(language: language)
  end

  def input_digest
    @input_digest ||= Digest::SHA256.hexdigest(
      {
        prompt: prompt,
        base_summary_id: base_summary.id,
        base_summary_updated_at: base_summary.updated_at&.iso8601,
        base_summary_body: base_summary.body,
        language: language,
        locale: locale,
        model: model,
        provider: provider
      }.to_json
    )
  end

  def metadata
    {
      base_summary_id: base_summary.id,
      source_language: base_summary.language,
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
end
