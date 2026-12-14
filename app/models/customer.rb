class Customer < ApplicationRecord
    has_secure_password(validations: false)
    validates(:password, confirmation: true)
    validates(:password_confirmation, presence: true)

    has_many :reservations
    has_many :favorites
    has_many :favorite_products, through: :favorites, source: :product_master

     def self.classlist
       [["K1","K1"],["K2","K2"],["K3","K3"],
        ["D3","D3"],
        ["EC1","EC1"],["EC2","EC2"],
        ["E3","E3"],
        ["J1","J1"],["J2","J2"],["J3","J3"],
        ["F1","F1"],["F2","F2"],["F3","F3"],
        ["M1","M1"],["M2","M2"],["M3","M3"],
        ["教職員","教職員"]] 
    end

    
end
