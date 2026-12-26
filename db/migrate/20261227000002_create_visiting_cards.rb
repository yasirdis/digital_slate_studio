class CreateVisitingCards < ActiveRecord::Migration[8.1]
  def change
    create_table :visiting_cards do |t|
      t.references :user, null: false, foreign_key: true
      t.string :slug, null: false
      t.string :business_name, null: false
      t.string :tagline
      t.string :phone
      t.string :whatsapp
      t.string :email
      t.text :address
      t.string :maps_url
      t.string :primary_color, null: false, default: "#0F172A"
      t.string :accent_color, null: false, default: "#2563EB"
      t.string :theme_preset, null: false, default: "slate"
      t.jsonb :feature_flags, null: false, default: {}
      t.integer :status, null: false, default: 0
      t.datetime :expires_at
      t.datetime :archived_at

      t.timestamps
    end

    add_index :visiting_cards, :slug, unique: true
    add_index :visiting_cards, :status
    add_index :visiting_cards, :expires_at
    add_index :visiting_cards, :archived_at
    add_index :visiting_cards, :feature_flags, using: :gin
  end
end
