class ConsigneesController < ApplicationController
  before_action :set_consignee, only: %i[edit update destroy]

  def index
    @consignees = current_user.business.consignees.order(:name, :city)
  end

  def new
    @consignee = current_user.business.consignees.new
  end

  def create
    @consignee = current_user.business.consignees.new(consignee_params)

    if @consignee.save
      redirect_to consignees_path, notice: "Consignee saved successfully."
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit; end

  def update
    if @consignee.update(consignee_params)
      redirect_to consignees_path, notice: "Consignee updated successfully."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @consignee.destroy
    redirect_to consignees_path, notice: "Consignee deleted successfully."
  rescue ActiveRecord::DeleteRestrictionError
    redirect_to consignees_path, alert: "Consignee cannot be deleted because invoices already use it."
  end

  private

  def set_consignee
    @consignee = current_user.business.consignees.find(params[:id])
  end

  def consignee_params
    params.require(:consignee).permit(
      :name,
      :address_line_1,
      :address_line_2,
      :city,
      :country,
      :notify_party_name,
      :notify_party_address_line_1,
      :notify_party_address_line_2,
      :notify_party_city,
      :notify_party_country
    )
  end
end
