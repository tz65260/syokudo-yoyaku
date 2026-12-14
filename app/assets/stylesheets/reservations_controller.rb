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
    classroom = session[:classroom]
    name = session[:name]
    @reservation_open = Time.current.hour >= 9 && Time.current.hour < reservations_kensaku_path
    @customers = Customer.all
    @customers = @customers.where(classroom: classroom) if classroom.present?
    @customers = @customers.where("name LIKE ?", "%#{name}%") if name.present?

    @reservation = Reservation.new
    @product_masters = ProductMaster.all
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
        # 商品が1つ以上選択されているか確認
    selected_products = (params[:products] || {}).values.select do |data|
      data[:selected] == "1" && data[:quantity].to_i > 0
    end

    if selected_products.empty?
      redirect_to new_reservation_path,
                  alert: "商品を1つ以上選択してください。"
      return
    end
    # 予約受付時間を9:00〜15:00に制限
    current_time = Time.current

    unless current_time.hour >= 9 && current_time.hour < 15
      redirect_to new_reservation_path,
                  alert: "現在、予約受付時間外のため予約できません。受付時間は9:00〜15:00です。"
      return
    end

    # 受取日を計算（翌日が土日の場合は月曜日にする）
        # 受取日を計算（土日・祝日を避ける）
    pickup_date = Date.current + 1.day

    while pickup_date.saturday? ||
          pickup_date.sunday? ||
          VerifiedHolidays.holiday?(pickup_date)
      pickup_date += 1.day
    end

    # 今回の予約全体で使う予約番号
   reservation_group_id = Reservation.where(pickup_date: pickup_date) .maximum(:reservation_group_id).to_i + 1

    # 選択された商品を予約する
        (params[:products] || {}).each do |product_id, data|
      next unless data[:selected] == "1" && data[:quantity].to_i > 0

      Reservation.create!(
        product_master_id: product_id,
        classroom: params[:reservation][:classroom],
        name: params[:reservation][:name],
        number_of_pieces: data[:quantity],
        reservation_group_id: reservation_group_id,
        pickup_date: pickup_date
      )
    end

    # 予約完了画面へ移動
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