require "test_helper"

class ProductMastersControllerTest < ActionDispatch::IntegrationTest
  setup do
    @product_master = product_masters(:one)
  end

  test "should get index" do
    get product_masters_url
    assert_response :success
  end

  test "should get new" do
    get new_product_master_url
    assert_response :success
  end

  test "should create product_master" do
    assert_difference("ProductMaster.count") do
      post product_masters_url, params: { product_master: { carry_over: @product_master.carry_over, inventory: @product_master.inventory, note: @product_master.note, number_of_issues: @product_master.number_of_issues, number_of_stock: @product_master.number_of_stock, picture: @product_master.picture, price: @product_master.price, product_name: @product_master.product_name } }
    end

    assert_redirected_to product_master_url(ProductMaster.last)
  end

  test "should show product_master" do
    get product_master_url(@product_master)
    assert_response :success
  end

  test "should get edit" do
    get edit_product_master_url(@product_master)
    assert_response :success
  end

  test "should update product_master" do
    patch product_master_url(@product_master), params: { product_master: { carry_over: @product_master.carry_over, inventory: @product_master.inventory, note: @product_master.note, number_of_issues: @product_master.number_of_issues, number_of_stock: @product_master.number_of_stock, picture: @product_master.picture, price: @product_master.price, product_name: @product_master.product_name } }
    assert_redirected_to product_master_url(@product_master)
  end

  test "should destroy product_master" do
    assert_difference("ProductMaster.count", -1) do
      delete product_master_url(@product_master)
    end

    assert_redirected_to product_masters_url
  end
end
