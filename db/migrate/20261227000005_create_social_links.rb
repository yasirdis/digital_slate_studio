class CreateSocialLinks < ActiveRecord::Migration[8.1]
  def change
    create_table :social_links do |t|
      t.references :visiting_card, null: false, foreign_key: true
      t.integer :link_kind, null: false, default: 0
      t.string :platform, null: false, default: "website"
      t.string :label
      t.string :url, null: false
      t.string :icon_key
      t.integer :position, null: false, default: 0
      t.boolean :is_active, null: false, default: true

      t.timestamps
    end

    add_index :social_links, %i[visiting_card_id position]
    add_index :social_links, %i[visiting_card_id platform]
    add_index :social_links, %i[visiting_card_id is_active]
  end
end
