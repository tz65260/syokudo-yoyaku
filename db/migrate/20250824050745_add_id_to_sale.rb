class AddIdToSale < ActiveRecord::Migration[8.0]
  def change
    add_column :sales, :sale_total_id, :integer
  end
end
