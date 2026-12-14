json.extract! reservation, :id, :product_master_id, :customer_id, :total_price, :number_of_pieces, :pickuptime, :created_at, :updated_at
json.url reservation_url(reservation, format: :json)
