class ProductMaster < ApplicationRecord
 mount_uploader :picture, PictureUploader
 has_many :reservations
 has_many :sale
  def number_of_issues
    sale.sum(:number_of_pieces)
 end
 def inventory
    @yoyaku=reservations.present? ? reservations.sum(:number_of_pieces) : 0
    (number_of_stock || 0)-((number_of_issues || 0)+@yoyaku)
 end
 def carry_over
    reservations.present? ? reservations.sum(:number_of_pieces) : 0
 end
end
