class CreateSales < ActiveRecord::Migration[8.0]
  def change
    create_table :sales do |t|
      t.integer :product_master_id
      t.integer :sum
      t.integer :total_quantity
      t.integer :total_sum
      t.integer :number_of_pieces

      t.timestamps
    end
  end
end
