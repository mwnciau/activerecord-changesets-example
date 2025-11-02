class AddressesController < ApplicationController
  def edit
    @address = Address.find(params[:id])
  end

  def update
    @address = Address.find(params[:id])
    @address.assign_attributes(address_params)

    if @address.save(context: :update_street)
      redirect_to @address.person
    else
      render :edit, status: :unprocessable_entity
    end
  end

  private def address_params = params.expect(address: [ :street ])
end
