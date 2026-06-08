class CreateProductReviewSummaries < ActiveRecord::Migration[8.1]
  def change
    create_table :product_review_summaries do |t|
      t.references :product, null: false, foreign_key: true
      t.references :base_summary, foreign_key: { to_table: :product_review_summaries }
      t.string :language, null: false
      t.string :generation_mode, null: false
      t.text :body, null: false
      t.string :input_digest, null: false
      t.string :model
      t.string :provider
      t.json :metadata, default: {}, null: false

      t.timestamps
    end

    add_index :product_review_summaries, [ :product_id, :language ], unique: true
  end
end
