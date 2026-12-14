json.extract! product_master, :id, :product_name, :price, :carry_over, :number_of_stock, :number_of_issues, :note, :picture, :inventory, :created_at, :updated_at
json.url product_master_url(product_master, format: :json)
