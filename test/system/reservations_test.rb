require "application_system_test_case"

class ReservationsTest < ApplicationSystemTestCase
  setup do
    @reservation = reservations(:one)
  end

  test "visiting the index" do
    visit reservations_url
    assert_selector "h1", text: "Reservations"
  end

  test "should create reservation" do
    visit reservations_url
    click_on "New reservation"

    fill_in "Customer", with: @reservation.customer_id
    fill_in "Number of pieces", with: @reservation.number_of_pieces
    fill_in "Pickuptime", with: @reservation.pickuptime
    fill_in "Product master", with: @reservation.product_master_id
    fill_in "Total price", with: @reservation.total_price
    click_on "Create Reservation"

    assert_text "Reservation was successfully created"
    click_on "Back"
  end

  test "should update Reservation" do
    visit reservation_url(@reservation)
    click_on "Edit this reservation", match: :first

    fill_in "Customer", with: @reservation.customer_id
    fill_in "Number of pieces", with: @reservation.number_of_pieces
    fill_in "Pickuptime", with: @reservation.pickuptime
    fill_in "Product master", with: @reservation.product_master_id
    fill_in "Total price", with: @reservation.total_price
    click_on "Update Reservation"

    assert_text "Reservation was successfully updated"
    click_on "Back"
  end

  test "should destroy Reservation" do
    visit reservation_url(@reservation)
    click_on "Destroy this reservation", match: :first

    assert_text "Reservation was successfully destroyed"
  end
end
