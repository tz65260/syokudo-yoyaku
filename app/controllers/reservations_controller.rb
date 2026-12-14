class ReservationsController < ApplicationController
  def top
  @reservation_ids = params[:ids]
  end
    # 予約番号確認
  def lookup
   @classrooms = Reservation.where.not(classroom: [nil, ""])
                         .distinct
                         .order(:classroom)
                         .pluck(:classroom)
    @reservations = Reservation.none

    if params[:classroom].present? && params[:name].present?
      @reservations = Reservation
        .includes(:product_master)
        .where(
          classroom: params[:classroom],
          name: params[:name]
        )
        .where("pickup_date >= ?", Date.current)
        .order(:pickup_date, :reservation_group_id, :id)
    end
  end

  def mise
    @customers = Customer.all
    @product_masters = ProductMaster.all
    @reservations = Reservation.all.order(
      Arel.sql("CASE WHEN status = '受取済み' THEN 1 ELSE 0 END"),
      id: :asc
    )
  end
  # GET /reservations or /reservations.json
  def index
    #@reservations = Reservation.all
    @customers = Customer.all
    @product_masters = ProductMaster.all
    @reservations = Reservation.includes(:product_master)

    if session[:classroom].present?
    @reservations = @reservations.where(classroom: session[:classroom])
    end

    if session[:pickuptime].present?
      pickuptime_value = session[:pickuptime].strip
      @reservations = @reservations.where("pickuptime LIKE ?", "%#{pickuptime_value}%")
    end

    if session[:name].present?
      @reservations = @reservations.where("name LIKE ?", "%#{session[:name]}%")
    end
  end

  # GET /reservations/1 or /reservations/1.json
  def show
  end

  # GET /reservations/new
  def new
    @reservation_open = Time.current.hour >= 9 && Time.current.hour < 15
   
    @reservation = Reservation.new
    
@product_masters = ProductMaster.all

# 特別商品の予約上限
@special_product_limits = {
  "あげさん" => 5,
  "ばくだん" => 2
}

# 翌営業日の受取日を計算
pickup_date = Date.current + 1.day

while pickup_date.saturday? ||
      pickup_date.sunday? ||
      VerifiedHolidays.holiday?(pickup_date)
  pickup_date += 1.day
end

# 商品ごとの残り予約数を計算
@special_product_remaining = {}

@product_masters.each do |product|
  limit = @special_product_limits[product.product_name]

  next unless limit

  reserved = Reservation.where(
    product_master_id: product.id,
    pickup_date: pickup_date
  ).sum(:number_of_pieces)

  @special_product_remaining[product.id] = [
    limit - reserved,
    0
  ].max
end

  end

  # GET /reservations/1/edit
  def edit
    classroom = session[:classroom]
    name = session[:name]
    @customers = Customer.all
    @customers = @customers.where(classroom: classroom) if classroom.present?
    @customers = @customers.where("name LIKE ?", "%#{name}%") if name.present?

    @reservation = Reservation.find(params[:id])
    @product_masters = ProductMaster.all

  end

    # POST /reservations
  
def create
  # クラス・名前の入力チェック
  if params[:reservation].blank? ||
     params[:reservation][:classroom].blank? ||
     params[:reservation][:name].blank?

    redirect_to new_reservation_path,
                alert: "クラスと名前を入力してください。"
    return
  end

  # 選択された商品を取得
  selected_products = (params[:products] || {}).select do |product_id, data|
    data[:selected] == "1" && data[:quantity].to_i > 0
  end

  if selected_products.empty?
    redirect_to new_reservation_path,
                alert: "商品を1つ以上選択してください。"
    return
  end

  # 予約受付時間の確認
  current_time = Time.current

  unless current_time.hour >= 9 && current_time.hour < 15
    redirect_to new_reservation_path,
                alert: "現在、予約受付時間外のため予約できません。受付時間は9:00〜15:00です。"
    return
  end

  # 受取日を計算（土日・祝日を避ける）
  pickup_date = Date.current + 1.day

  while pickup_date.saturday? ||
        pickup_date.sunday? ||
        VerifiedHolidays.holiday?(pickup_date)
    pickup_date += 1.day
  end

  # 特別商品のIDを取得
  special_products = ProductMaster.where(
    product_name: ["あげさん", "ばくだん"]
  ).pluck(:product_name, :id).to_h

  unless special_products.keys.sort == ["あげさん", "ばくだん"].sort
    redirect_to new_reservation_path,
                alert: "あげさん・ばくだんの商品登録を確認してください。"
    return
  end

  special_ids = special_products.values.map(&:to_s)

  # 今回選択された特別商品
  selected_special = selected_products.select do |product_id, data|
    special_ids.include?(product_id.to_s)
  end

  # あげさんとばくだんの同時予約は禁止
 if selected_special.keys.length > 1
    redirect_to new_reservation_path,
                alert: "あげさんとばくだんは、どちらか一方だけ予約できます。"
    return
  end

  # 特別商品は1人1個まで
  selected_special.each do |product_id, data|
    if data[:quantity].to_i != 1
      redirect_to new_reservation_path,
                  alert: "あげさん・ばくだんは1人1個までです。"
      return
    end
  end

  # 予約者情報
  classroom = params[:reservation][:classroom]
  name = params[:reservation][:name]

  # 既に同じ受取日に特別商品を予約していないか確認
if selected_special.present?
    already_reserved = Reservation.where(
      classroom: classroom,
      name: name,
      pickup_date: pickup_date,
      product_master_id: special_ids
    ).exists?

    if already_reserved
      redirect_to new_reservation_path,
                  alert: "あげさん・ばくだんはどちらか1個までです！"
      return
    end
  end

  # 特別商品の予約上限を確認
  limits = {
    "あげさん" => 5,
    "ばくだん" => 2
  }

  selected_special.each do |product_id, data|
    product_name = special_products.key(product_id.to_i)
    limit = limits[product_name]

    total_reserved = Reservation.where(
      product_master_id: product_id,
      pickup_date: pickup_date
    ).sum(:number_of_pieces)

    if total_reserved + data[:quantity].to_i > limit
      remaining = [limit - total_reserved, 0].max

      redirect_to new_reservation_path,
                  alert: "#{product_name}の予約上限に達しています。残り予約可能数：#{remaining}個"
      return
    end
  end

  # 予約番号を決定
reservation_group_id =
  Reservation.where(pickup_date: pickup_date)
             .maximum(:reservation_group_id).to_i + 1

# 予約を登録
Reservation.transaction do
  selected_products.each do |product_id, data|
    Reservation.create!(
      product_master_id: product_id,
      classroom: classroom,
      name: name,
      number_of_pieces: data[:quantity],
      reservation_group_id: reservation_group_id,
      pickup_date: pickup_date
    )
  end
end

# 予約完了画面へ
redirect_to reservations_top_path(ids: [reservation_group_id])
end

def update
  @reservation = Reservation.find(params[:id])
  @customers = Customer.all
  @product_masters = ProductMaster.all

  product_master = ProductMaster.find(@reservation.product_master_id)

  #現在の予約合計
  total_reserved = product_master.carry_over + product_master.number_of_issues

  # 新しい個数
  new_number = reservation_params[:number_of_pieces].to_i

  # 更新後の予約合計（＝自分以外の予約 + 今回の予約）
  total_after_new = total_reserved - @reservation.number_of_pieces.to_i + new_number

  respond_to do |format|
    if total_after_new > product_master.number_of_stock
      remaining = product_master.number_of_stock - (total_reserved - @reservation.number_of_pieces.to_i)

      @reservation.errors.add(
        :number_of_pieces,
        "が在庫数（#{product_master.number_of_stock}）を超えています。残り: #{remaining}"
      )
      format.html { render :edit, status: :unprocessable_entity }
      format.json { render json: @reservation.errors, status: :unprocessable_entity }
    else
      if @reservation.update(reservation_params)
        format.html { redirect_to @reservation, notice: "予約情報を編集しました。" }
        format.json { render :show, status: :ok, location: @reservation }
      else
        format.html { render :edit, status: :unprocessable_entity }
        format.json { render json: @reservation.errors, status: :unprocessable_entity }
      end
    end

    # フィルター処理
    classroom = session[:classroom]
    name = session[:name]
    @customers = Customer.all
    @customers = @customers.where(classroom: classroom) if classroom.present?
    @customers = @customers.where("name LIKE ?", "%#{name}%") if name.present?
  end
end



  # DELETE /reservations/1 or /reservations/1.json
  def destroy
    @reservation.destroy!

    respond_to do |format|
      format.html { redirect_to reservations_path, status: :see_other, notice: "予約情報を削除しました。" }
      format.json { head :no_content }
    end
  end

  private
    # Use callbacks to share common setup or constraints between actions.
    def set_reservation
      @reservation = Reservation.find(params.expect(:id))
    end

    # Only allow a list of trusted parameters through.
    def reservation_params
  params.require(:reservation).permit(
    :product_master_id,
    :classroom,
    :name,
    :number_of_pieces
  )
end

end