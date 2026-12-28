class CreateEnquiries < ActiveRecord::Migration[8.1]
  def change
    create_table :enquiries do |t|
      t.integer :enquiry_type, null: false, default: 0
      t.string :name, null: false
      t.string :contact_info, null: false
      t.string :business_type
      t.string :subject
      t.text :message, null: false
      t.integer :status, null: false, default: 0

      t.timestamps
    end

    add_index :enquiries, :enquiry_type
    add_index :enquiries, :status
    add_index :enquiries, :created_at
  end
end
