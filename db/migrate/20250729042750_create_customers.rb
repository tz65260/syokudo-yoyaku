class CreateCustomers < ActiveRecord::Migration[8.0]
  def change
    create_table :customers do |t|
      t.string :classroom
      t.string :name
      t.string :password_digest

      t.timestamps
    end
  end
end
