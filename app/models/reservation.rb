class Reservation < ApplicationRecord
  belongs_to :product_master
  #belongs_to :customer, optional: true
    

    
    def total_price
        product_master.price*number_of_pieces.to_i
    end
end
