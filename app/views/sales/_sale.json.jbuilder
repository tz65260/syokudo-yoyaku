json.extract! sale, :id, :product_master_id, :sum, :total_quantity, :total_sum, :number_of_pieces, :created_at, :updated_at
json.url sale_url(sale, format: :json)
