class CreateReservations < ActiveRecord::Migration[8.0]
  def change
    create_table :reservations do |t|
      t.integer :product_master_id
      t.integer :customer_id
      t.integer :total_price
      t.integer :number_of_pieces
      t.string :pickuptime

      t.timestamps
    end
  end
end
