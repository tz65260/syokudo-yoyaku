class AddProcessedFlagToReservations < ActiveRecord::Migration[8.0]
  def change
    add_column :reservations, :processed_fiag, :integer, default: 0, null: false
  end
end
