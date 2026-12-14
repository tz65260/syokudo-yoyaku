class CustomersController < ApplicationController
  before_action :set_customer, only: %i[ show edit update destroy ]

  # GET /customers or /customers.json
  def index
    @customers = Customer.all
  end

  # GET /customers/1 or /customers/1.json
  def show
  end
  def top
    @customers = Customer.all
    
  end
  def confirm_password
    @customers = Customer.new
  end
 
  def confirm_password_process
    puts "----- in confirm password process ----"
    puts "PARAMETER:"
    p customer_params_with_confirmation
    @customers = Customer.new(customer_params_with_confirmation)
    puts "@CUSTOMER:"
    p @customers
    puts "@CUSTOMER.VALID?"
    p @customers.valid?
    p @customers.errors.messages
 
    redirect_to confirm_password_path and return
  end
  # GET /customers/new
  def new
    @customer = Customer.new
  end

  # GET /customers/1/edit
  def edit
  end

  # POST /customers or /customers.json
  def create
  @customer = Customer.new(customer_params)

    respond_to do |format|
      if @customer.save
        # 🔽 登録後、自動ログイン処理（searchアクションと同じこと）
        session[:customer_id] = @customer.id
        session[:classroom] = classroom
        session[:name] = name

        format.html { redirect_to reservations_path(classroom: @customer.classroom, name: @customer.name), notice: "新規登録が完了し、ログインしました。" }
        format.json { render :show, status: :created, location: @customer }
      else
        format.html { render :new, status: :unprocessable_entity }
        format.json { render json: @customer.errors, status: :unprocessable_entity }
      end
    end
  end
  def search
  classroom = params[:classroom]
  name = params[:name]
  password = params[:password]

  @customer = Customer.find_by(classroom: classroom, name: name)

  if @customer && @customer.authenticate(password)
    session[:customer_id] = @customer.id
    session[:classroom] = @customer.classroom
    session[:name] = @customer.name
    redirect_to reservations_path(classroom: classroom, name: name), notice: "ログインできました。"
  else
    flash.now[:notice] = "ユーザーまたはパスワードが違います。"
    render :top
  end
end


  def logout
  reset_session
  redirect_to root_path, notice: "ログアウトしました。"
  end

  
def kensaku
  classroom = params[:classroom]
  name = params[:name]

  @res_data = Reservation.select(
    :id,
    :customer_id,
    :classroom,
    :name,
    :product_master_id,
    :number_of_pieces,
    :pickuptime,
    :total_price,
    :reservation_group_id
  ).where(processed_fiag: 0)

  @res_data = @res_data.where(classroom: classroom) if classroom.present?
  @res_data = @res_data.where("name LIKE ?", "%#{name}%") if name.present?

  @res_data = @res_data.order(:id).page(params[:page]).per(5)
end

  # PATCH/PUT /customers/1 or /customers/1.json
  def update
    respond_to do |format|
      if @customer.update(customer_params)
        format.html { redirect_to @customer, notice: "顧客情報を更新しました。" }
        format.json { render :show, status: :ok, location: @customer }
      else
        format.html { render :edit, status: :unprocessable_entity }
        format.json { render json: @customer.errors, status: :unprocessable_entity }
      end
    end
  end

  # DELETE /customers/1 or /customers/1.json
  def destroy
    @customer.destroy!

    respond_to do |format|
      format.html { redirect_to customers_path, status: :see_other, notice: "顧客情報を削除しました。" }
      format.json { head :no_content }
    end
  end

  private
    # Use callbacks to share common setup or constraints between actions.
    def set_customer
      @customer = Customer.find(params.expect(:id))
    end
    def user_params_with_confirmation
      params.require(:customer).permit( :classroom, :name, :password, :password_confirmation)
    end
    # Only allow a list of trusted parameters through.
    def customer_params
      params.expect(customer: [ :classroom, :name, :password_digest ])
      params.require(:customer).permit( :classroom, :name, :password, :password_confirmation)
    end
end
