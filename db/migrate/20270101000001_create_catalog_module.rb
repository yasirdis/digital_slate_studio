class CreateCatalogModule < ActiveRecord::Migration[8.1]
  def change
    create_table :catalogs do |t|
      t.references :user, null: false, foreign_key: true
      t.string :slug, null: false
      t.string :business_name, null: false
      t.string :tagline
      t.string :business_category
      t.text :short_intro
      t.text :detailed_description
      t.text :mission_vision
      t.text :objectives
      t.integer :established_year
      t.text :address
      t.string :maps_url
      t.string :phone
      t.string :whatsapp
      t.string :email
      t.string :website
      t.string :business_hours
      t.jsonb :social_links, default: {}, null: false
      t.string :theme_preset, default: "corporate-business", null: false
      t.string :plan_key, default: "basic", null: false
      t.jsonb :visibility_flags, default: {}, null: false
      t.jsonb :customization, default: {}, null: false
      t.integer :status, default: 0, null: false
      t.datetime :expires_at
      t.datetime :archived_at

      t.timestamps
    end

    add_index :catalogs, :slug, unique: true
    add_index :catalogs, :status
    add_index :catalogs, :archived_at
    add_index :catalogs, :expires_at
    add_index :catalogs, :plan_key
    add_index :catalogs, :theme_preset
    add_index :catalogs, :visibility_flags, using: :gin
    add_index :catalogs, :customization, using: :gin
    add_index :catalogs, :social_links, using: :gin

    create_table :catalog_products do |t|
      t.references :catalog, null: false, foreign_key: true
      t.string :slug, null: false
      t.string :name, null: false
      t.text :short_description
      t.text :detailed_description
      t.integer :price_paise
      t.integer :discounted_price_paise
      t.string :currency, default: "INR", null: false
      t.string :category
      t.string :sku
      t.string :brand
      t.string :availability, default: "in_stock", null: false
      t.jsonb :specifications, default: [], null: false
      t.jsonb :features, default: [], null: false
      t.text :additional_info
      t.boolean :featured, default: false, null: false
      t.boolean :has_detail_page, default: true, null: false
      t.jsonb :field_visibility, default: {}, null: false
      t.integer :position, default: 0, null: false
      t.integer :status, default: 0, null: false
      t.datetime :archived_at

      t.timestamps
    end

    add_index :catalog_products, %i[catalog_id slug], unique: true
    add_index :catalog_products, %i[catalog_id status position]
    add_index :catalog_products, %i[catalog_id featured]
    add_index :catalog_products, :category
    add_index :catalog_products, :archived_at
    add_index :catalog_products, :specifications, using: :gin
    add_index :catalog_products, :features, using: :gin

    create_table :catalog_services do |t|
      t.references :catalog, null: false, foreign_key: true
      t.string :slug, null: false
      t.string :name, null: false
      t.text :short_description
      t.text :detailed_description
      t.integer :price_paise
      t.string :price_label
      t.string :currency, default: "INR", null: false
      t.string :category
      t.string :duration
      t.jsonb :features, default: [], null: false
      t.text :additional_info
      t.boolean :featured, default: false, null: false
      t.boolean :has_detail_page, default: true, null: false
      t.jsonb :field_visibility, default: {}, null: false
      t.integer :position, default: 0, null: false
      t.integer :status, default: 0, null: false
      t.datetime :archived_at

      t.timestamps
    end

    add_index :catalog_services, %i[catalog_id slug], unique: true
    add_index :catalog_services, %i[catalog_id status position]
    add_index :catalog_services, %i[catalog_id featured]
    add_index :catalog_services, :category
    add_index :catalog_services, :archived_at
    add_index :catalog_services, :features, using: :gin
  end
end
