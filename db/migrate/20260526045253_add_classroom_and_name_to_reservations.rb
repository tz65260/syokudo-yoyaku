class AddClassroomAndNameToReservations < ActiveRecord::Migration[8.0]
  def change
    add_column :reservations, :classroom, :string
    add_column :reservations, :name, :string
  end
end
