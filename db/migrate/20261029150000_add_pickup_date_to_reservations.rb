class AddPickupDateToReservations < ActiveRecord::Migration[8.0]
  def change
    add_column :reservations, :pickup_date, :date
  end
end