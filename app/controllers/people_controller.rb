class PeopleController < ApplicationController
  def index
    @people = Person.includes(:addresses).all
  end

  def show
    @person = Person.find(params[:id])
  end

  def new
    @person = Person.new
    ensure_minimum_addresses
  end


  def create
    @person = Person.new(person_params)

    if @person.save
      redirect_to @person
    else
      ensure_minimum_addresses
      render :new, status: :unprocessable_entity
    end
  end

  def edit
    @person = Person.find(params[:id])
    ensure_minimum_addresses
  end

  def update
    @person = Person.find(params[:id])

    if @person.update(person_params)
      redirect_to @person
    else
      ensure_minimum_addresses
      render :edit, status: :unprocessable_entity
    end
  end

  private def person_params = params.expect(person: [ :name, :title, addresses_attributes: [[ :id, :kind, :street, :_destroy ]] ])

  private def ensure_minimum_addresses
    addresses_needed = 2 - @person.addresses.count
    addresses_needed.times { @person.addresses.build }
  end
end
