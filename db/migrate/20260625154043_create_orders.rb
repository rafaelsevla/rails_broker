class CreateOrders < ActiveRecord::Migration[8.1]
  def change
    create_table :orders do |t|
      t.references :user, null: false, foreign_key: true
      t.string :asset, null: false
      t.string :side, null: false
      t.decimal :price, precision: 15, scale: 2
      t.decimal :quantity, precision: 15, scale: 8, null: false
      t.string :status, null: false, default: 'pending'
      t.string :external_id
      t.string :client_order_id, null: false

      t.timestamps
    end

    add_index :orders, :client_order_id, unique: true
    add_index :orders, :external_id, unique: true
    add_index :orders, :status
    add_index :orders, [ :user_id, :status ]
    add_index :orders, [ :asset, :status ]
  end
end
