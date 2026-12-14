class AddReservationIdToSale < ActiveRecord::Migration[8.0]
  def change
    add_column :sales, :reservation_id, :integer
  end
end
