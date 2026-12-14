class AddProductNameToSales < ActiveRecord::Migration[8.0]
  def change
    add_column :sales, :product_name, :string
  end
end
