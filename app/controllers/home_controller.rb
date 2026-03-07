class HomeController < ApplicationController
  def show
    @consignees = current_user.business.consignees.order(:name, :city)
    @invoices = current_user.business.invoices.includes(:user).order(created_at: :desc)
  end
end
