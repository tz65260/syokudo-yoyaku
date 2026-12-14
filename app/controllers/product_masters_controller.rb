class ProductMastersController < ApplicationController
  before_action :set_product_master, only: %i[ show edit update destroy ]

  # GET /product_masters or /product_masters.json
  def index
    @product_masters = ProductMaster.all
  end

  # GET /product_masters/1 or /product_masters/1.json
  def show
  end

  # GET /product_masters/new
  def new
    @product_master = ProductMaster.new
  end

  # GET /product_masters/1/edit
  def edit
  end

  # POST /product_masters or /product_masters.json
  def create
    @product_master = ProductMaster.new(product_master_params)

    respond_to do |format|
      if @product_master.save
        format.html { redirect_to @product_master, notice: "新規登録が完了しました。" }
        format.json { render :show, status: :created, location: @product_master }
      else
        format.html { render :new, status: :unprocessable_entity }
        format.json { render json: @product_master.errors, status: :unprocessable_entity }
      end
    end
  end

  # PATCH/PUT /product_masters/1 or /product_masters/1.json
  def update
    respond_to do |format|
      if @product_master.update(product_master_params)
        format.html { redirect_to @product_master, notice: "登録内容が編集されました。" }
        format.json { render :show, status: :ok, location: @product_master }
      else
        format.html { render :edit, status: :unprocessable_entity }
        format.json { render json: @product_master.errors, status: :unprocessable_entity }
      end
    end
  end

  # DELETE /product_masters/1 or /product_masters/1.json
  def destroy
    @product_master.destroy!

    respond_to do |format|
      format.html { redirect_to product_masters_path, status: :see_other, notice: "商品情報が削除されました。" }
      format.json { head :no_content }
    end
  end

  private
    # Use callbacks to share common setup or constraints between actions.
    def set_product_master
      @product_master = ProductMaster.find(params.expect(:id))
    end

    # Only allow a list of trusted parameters through.
    def product_master_params
      params.expect(product_master: [ :product_name, :price, :carry_over, :number_of_stock, :number_of_issues, :note, :picture, :inventory ])
    end
end
