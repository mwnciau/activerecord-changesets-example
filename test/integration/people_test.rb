require "test_helper"

class PeopleTest < ActionDispatch::IntegrationTest

  test "index" do
    Person.create!(name: "John Doe", title: "Mr")
    Person.create!(name: "Jane Doe", title: "Ms")

    get people_path

    assert_response :success
    assert_see_in_order "John Doe", "Jane Doe"
  end

  test "show" do
    person = Person.create!(name: "Grace Hopper", title: "Dr")
    Address.create!(person: person, kind: "Home", street: "123 COBOL St")

    get person_path(person)

    assert_response :success
    assert_see_in_order "Dr Grace Hopper", "Home", "123 COBOL St"
  end

  test "new" do
    get new_person_path

    assert_response :success
    assert_see "New person"

    assert_select "form" do
      assert_select "input[name='person[name]']"
      assert_select "select[name='person[title]']"
      assert_select "select[name='person[addresses_attributes][0][kind]']", count: 1
      assert_select "input[name='person[addresses_attributes][0][street]']", count: 1
      assert_select "select[name='person[addresses_attributes][1][kind]']", count: 1
      assert_select "input[name='person[addresses_attributes][1][street]']", count: 1
    end
  end

  test "create" do
    params = {
      person: {
        name: "Ada Lovelace",
        title: "Dr",
        addresses_attributes: {
          "0" => { kind: "Home", street: "12 Analytical Engine Way" },
          "1" => { kind: "Work", street: "1 Babbage Ln" }
        }
      }
    }

    post people_path, params: params

    person = Person.last!
    assert_redirected_to person_path(person)

    assert_equal 1, Person.count
    assert_equal 2, Address.count

    assert_equal "Ada Lovelace", person.name
    assert_equal "Dr", person.title
    assert_equal 2, person.addresses.size

    assert_equal "Home", person.addresses[0][:kind]
    assert_equal "12 Analytical Engine Way", person.addresses[0][:street]
    assert_equal "Work", person.addresses[1][:kind]
    assert_equal "1 Babbage Ln", person.addresses[1][:street]
  end

  test "create validates" do
    params = {
      person: {
        name: "",
        title: "Sir",
      }
    }

    post people_path, params: params

    assert_response :unprocessable_entity

    assert_equal 0, Person.count
    assert_see "Title is not included in the list"
    assert_see "Name can't be blank"
  end

  test "create extra parameters" do
    params = {
      person: {
        name: "Ada Lovelace",
        title: "Dr",
        size: "Large",
        addresses_attributes: {
          "0" => { kind: "Home", street: "12 Analytical Engine Way", postcode: "12345" },
        }
      }
    }

    post people_path, params: params

    person = Person.last!

    # Extra parameters are ignored and the request is successful
    assert_redirected_to person_path(person)
  end

  test "create missing parameters" do
    params = {
      person: {}
    }

    post people_path, params: params

    assert_response :bad_request
  end

  test "create rejects addresses with only kind (no street)" do
    params = {
      person: {
        name: "Ada Lovelace",
        title: "Dr",
        addresses_attributes: {
          "0" => { kind: "Home", street: "" },
          "1" => { kind: "Work", street: "1 Babbage Ln" }
        }
      }
    }

    post people_path, params: params

    person = Person.last!
    assert_redirected_to person_path(person)

    assert_equal 1, person.addresses.count
    assert_equal "Work", person.addresses[0][:kind]
    assert_equal "1 Babbage Ln", person.addresses[0][:street]
  end

  test "edit" do
    person = Person.create!(name: "Alan Turing", title: "Mr")
    Address.create!(person: person, kind: "Home", street: "456 Enigma Ave")

    get edit_person_path(person)

    assert_response :success
    assert_see "Edit person"

    assert_select "form" do
      assert_select "input[name='person[name]'][value='Alan Turing']"
      assert_select "select[name='person[title]']"
      assert_select "select[name='person[addresses_attributes][0][kind]']"
      assert_select "input[name='person[addresses_attributes][0][street]'][value='456 Enigma Ave']"
      assert_select "input[type='checkbox'][name='person[addresses_attributes][0][_destroy]']"
      assert_select "select[name='person[addresses_attributes][1][kind]']"
      assert_select "input[name='person[addresses_attributes][1][street]']"
      assert_select "input[type='checkbox'][name='person[addresses_attributes][1][_destroy]']", count: 0
    end
  end

  test "update" do
    person = Person.create!(name: "Margaret Hamilton", title: "Ms")
    home_address = Address.create!(person: person, kind: "Home", street: "789 Apollo Dr")

    params = {
      person: {
        name: "Marge Hamilton",
        title: "Dr",
        addresses_attributes: {
          "0" => { id: home_address.id, kind: "Home", street: "789 Apollo Drive", _destroy: "1" },
          "1" => { kind: "Work", street: "200 NASA Pkwy" }
        }
      }
    }

    patch person_path(person), params: params

    assert_redirected_to person_path(person)

    person.reload
    assert_equal "Dr", person.title
    assert_equal "Marge Hamilton", person.name
    assert_equal 1, person.addresses.count

    address = person.addresses.first
    assert_equal "Work", address.kind
    assert_equal "200 NASA Pkwy", address.street
  end

  test "update validates" do
    person = Person.create!(name: "Margaret Hamilton", title: "Ms")
    address = Address.create!(person: person, kind: "Home", street: "789 Apollo Dr")

    params = {
      person: {
        name: "",
        title: "Sir",
        addresses_attributes: {
          "0" => { id: address.id, kind: "Holiday home", street: "" },
        }
      }
    }

    patch person_path(person), params: params

    assert_response :unprocessable_entity

    person.reload
    assert_equal "Ms", person.title
    assert_equal "Margaret Hamilton", person.name
    assert_equal 1, person.addresses.count

    address.reload
    assert_equal "789 Apollo Dr", address.street
    assert_equal "Home", address.kind

    assert_see "Title is not included in the list"
    assert_see "Name can't be blank"
    assert_see "Kind is not included in the list"
    assert_see "Street can't be blank"
  end

  test "update extra parameters" do
    person = Person.create!(name: "Margaret Hamilton", title: "Ms")
    address = Address.create!(person: person, kind: "Home", street: "789 Apollo Dr")

    params = {
      person: {
        name: "Marge Hamilton",
        title: "Dr",
        size: "Large",
        addresses_attributes: {
          "0" => { id: address.id, kind: "Home", street: "789 Apollo Dr", postcode: "12345" },
        }
      }
    }

    patch person_path(person), params: params

    # Extra parameters are ignored and the request is successful
    assert_redirected_to person_path(person)
  end

  test "update missing parameters" do
    person = Person.create!(name: "Margaret Hamilton", title: "Ms")

    params = {
      person: {}
    }

    patch person_path(person), params: params

    assert_response :bad_request
  end
end
