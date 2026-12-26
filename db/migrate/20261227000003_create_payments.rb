class CreatePayments < ActiveRecord::Migration[8.1]
  def change
    create_table :payments do |t|
      t.references :user, null: false, foreign_key: true
      t.references :payable, polymorphic: true, null: false
      t.integer :amount_paise, null: false
      t.string :currency, null: false, default: "INR"
      t.string :payment_method, null: false, default: "upi"
      t.string :gateway, null: false, default: "razorpay"
      t.string :gateway_order_id
      t.string :gateway_payment_id
      t.integer :status, null: false, default: 0
      t.datetime :paid_at
      t.integer :period_days, null: false, default: 30
      t.jsonb :metadata, null: false, default: {}
      t.datetime :archived_at

      t.timestamps
    end

    add_index :payments, :gateway_order_id, unique: true, where: "gateway_order_id IS NOT NULL"
    add_index :payments, :gateway_payment_id, unique: true, where: "gateway_payment_id IS NOT NULL"
    add_index :payments, :status
    add_index :payments, :archived_at
  end
end
