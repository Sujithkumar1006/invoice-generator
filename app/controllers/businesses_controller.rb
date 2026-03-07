class BusinessesController < ApplicationController
  def edit
    @business = current_user.business
    @business.build_bank_detail if @business.bank_detail.blank?
  end

  def update
    @business = current_user.business
    @business.build_bank_detail if @business.bank_detail.blank?

    if @business.update(business_params)
      redirect_to root_path, notice: "Business details updated successfully."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  private

  def business_params
    params.require(:business).permit(
      :name,
      :address_line_1,
      :address_line_2,
      :city,
      :state,
      :pincode,
      :country,
      :gst_number,
      :iec_number,
      :invoice_business_code,
      :invoice_series_code,
      :lut_number,
      bank_detail_attributes: %i[id bank_name account_number ifsc_code branch swift_code]
    )
  end
end
