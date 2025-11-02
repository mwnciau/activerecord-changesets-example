require "test_helper"

class AddressesTest < ActionDispatch::IntegrationTest
  test "edit" do
    person = Person.create!(name: "123 My Street", title: "Mr")
    address = Address.create!(person: person, kind: "Home", street: "456 Enigma Ave")

    get edit_address_path(address)

    assert_response :success
    assert_see "Edit home address"

    assert_select "form" do
      assert_select "input[name='address[street]'][value='456 Enigma Ave']"
    end
  end

  test "update" do
    person = Person.create!(name: "Margaret Hamilton", title: "Ms")
    address = Address.create!(person: person, kind: "Home", street: "789 Apollo Dr")

    params = {
      address: {
        street: "200 NASA Pkwy"
      }
    }

    patch address_path(address), params: params

    assert_redirected_to person_path(person)

    address.reload
    assert_equal "200 NASA Pkwy", address.street
  end

  test "update validates empty" do
    person = Person.create!(name: "Margaret Hamilton", title: "Ms")
    address = Address.create!(person: person, kind: "Home", street: "789 Apollo Dr")

    params = {
      address: {
        street: ""
      }
    }

    patch address_path(address), params: params

    assert_response :unprocessable_entity

    address.reload
    assert_equal "789 Apollo Dr", address.street
  end

  # This form doesn't handle kind, so it would be counterintuitive for it to throw a validation error for kind.
  test "update does not validate kind" do
    person = Person.create!(name: "Margaret Hamilton", title: "Ms")

    # Create an invalid kind in the database. This could be caused by a change in validation.
    address = Address.new(person: person, kind: "Invalid", street: "789 Apollo Dr")
    address.save!(validate: false)

    params = {
      address: {
        street: "789 Apollo Drive"
      }
    }

    patch address_path(address), params: params

    assert_redirected_to person_path(person)

    address.reload
    assert_equal "789 Apollo Drive", address.street
  end

  test "update ignores kind" do
    person = Person.create!(name: "Margaret Hamilton", title: "Ms")
    address = Address.create!(person: person, kind: "Home", street: "789 Apollo Dr")

    params = {
      address: {
        kind: "Work",
        street: "200 NASA Pkwy"
      }
    }

    patch address_path(address), params: params

    # Extra parameters are ignored and the request is successful
    assert_redirected_to person_path(person)

    address.reload
    # Kind remains unchanged
    assert_equal "Home", address.kind
  end

  test "update missing parameters" do
    person = Person.create!(name: "Margaret Hamilton", title: "Ms")
    address = Address.create!(person: person, kind: "Home", street: "789 Apollo Dr")

    params = {
      address: {}
    }

    patch address_path(address), params: params

    assert_response :bad_request
  end
end
