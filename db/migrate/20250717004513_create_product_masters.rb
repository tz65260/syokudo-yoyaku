class CreateProductMasters < ActiveRecord::Migration[8.0]
  def change
    create_table :product_masters do |t|
      t.string :product_name
      t.integer :price
      t.integer :carry_over
      t.integer :number_of_stock
      t.integer :number_of_issues
      t.string :note
      t.string :picture
      t.integer :inventory

      t.timestamps
    end
  end
end
