
class Sale < ApplicationRecord
  belongs_to :sale_total
  belongs_to :product_master, optional: true
  belongs_to :reservation, optional: true

  def sum
    if product_master.present?
      product_master.price.to_i * number_of_pieces.to_i
    else
      0
    end
  end
end
