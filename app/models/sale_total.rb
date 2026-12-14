class SaleTotal < ApplicationRecord
  has_many :sales, dependent: :destroy
  accepts_nested_attributes_for :sales, allow_destroy: true
end
