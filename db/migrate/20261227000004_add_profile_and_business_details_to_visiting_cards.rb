class AddProfileAndBusinessDetailsToVisitingCards < ActiveRecord::Migration[8.1]
  def change
    change_table :visiting_cards, bulk: true do |t|
      # Personal Information
      t.string :designation
      t.string :professional_title
      t.text :bio
      t.text :about_me
      t.string :languages

      # Business Information
      t.text :business_description
      t.string :business_category
      t.string :business_website
      t.integer :established_year
      t.string :business_hours
      t.jsonb :services, null: false, default: []
      t.jsonb :products, null: false, default: []
      t.string :registration_number
      t.string :gst_number

      # Additional Contact Information
      t.string :secondary_phone
      t.string :secondary_email
    end

    add_index :visiting_cards, :business_category
    add_index :visiting_cards, :established_year
    add_index :visiting_cards, :services, using: :gin
    add_index :visiting_cards, :products, using: :gin
  end
end
