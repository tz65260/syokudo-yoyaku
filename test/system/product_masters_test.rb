require "application_system_test_case"

class ProductMastersTest < ApplicationSystemTestCase
  setup do
    @product_master = product_masters(:one)
  end

  test "visiting the index" do
    visit product_masters_url
    assert_selector "h1", text: "Product masters"
  end

  test "should create product master" do
    visit product_masters_url
    click_on "New product master"

    fill_in "Carry over", with: @product_master.carry_over
    fill_in "Inventory", with: @product_master.inventory
    fill_in "Note", with: @product_master.note
    fill_in "Number of issues", with: @product_master.number_of_issues
    fill_in "Number of stock", with: @product_master.number_of_stock
    fill_in "Picture", with: @product_master.picture
    fill_in "Price", with: @product_master.price
    fill_in "Product name", with: @product_master.product_name
    click_on "Create Product master"

    assert_text "Product master was successfully created"
    click_on "Back"
  end

  test "should update Product master" do
    visit product_master_url(@product_master)
    click_on "Edit this product master", match: :first

    fill_in "Carry over", with: @product_master.carry_over
    fill_in "Inventory", with: @product_master.inventory
    fill_in "Note", with: @product_master.note
    fill_in "Number of issues", with: @product_master.number_of_issues
    fill_in "Number of stock", with: @product_master.number_of_stock
    fill_in "Picture", with: @product_master.picture
    fill_in "Price", with: @product_master.price
    fill_in "Product name", with: @product_master.product_name
    click_on "Update Product master"

    assert_text "Product master was successfully updated"
    click_on "Back"
  end

  test "should destroy Product master" do
    visit product_master_url(@product_master)
    click_on "Destroy this product master", match: :first

    assert_text "Product master was successfully destroyed"
  end
end
