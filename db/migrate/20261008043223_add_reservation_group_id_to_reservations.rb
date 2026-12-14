class AddReservationGroupIdToReservations < ActiveRecord::Migration[8.0]
  def change
    add_column :reservations, :reservation_group_id, :integer
  end
end
