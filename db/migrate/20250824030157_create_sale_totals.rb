class CreateSaleTotals < ActiveRecord::Migration[8.0]
  def change
    create_table :sale_totals do |t|
      t.integer :amount

      t.timestamps
    end
  end
end
