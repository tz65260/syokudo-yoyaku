namespace :reservations do
  desc "受取日を過ぎた予約をリセット"
  task reset_daily: :environment do
    ActiveRecord::Base.transaction do
      Reservation.where("pickup_date <= ?", Date.current).destroy_all
    end

    puts "受取日を過ぎた予約のリセットが完了しました。"
  end
end