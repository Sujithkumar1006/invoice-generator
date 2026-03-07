class InvoicesController < ApplicationController
  before_action :set_invoice, only: %i[show edit update download]
  before_action :load_consignees, only: %i[new create edit update]

  def new
    @invoice = current_user.business.invoices.new(
      user: current_user,
      invoice_date: Date.current,
      buyer_order_date: Date.current,
      country_of_origin: "INDIA",
      pre_carriage_by: "SEA",
      mode_of_shipment: "CIF",
    )
    @invoice.consignee = @consignees.first if @consignees.one?
    @invoice.invoice_containers.build
    @invoice.invoice_items.build
  end

  def create
    @invoice = current_user.business.invoices.new
    @invoice.user = current_user
    assign_invoice_attributes

    if save_invoice_with_number
      redirect_to invoice_path(@invoice), notice: "Invoice saved successfully."
    else
      render :new, status: :unprocessable_entity
    end
  end

  def show; end

  def edit; end

  def update
    assign_invoice_attributes

    if @invoice.save
      redirect_to invoice_path(@invoice), notice: "Invoice updated successfully."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def download
    case params[:format_type]
    when "pdf"
      pdf = InvoicePdf.new(@invoice).render
      send_data pdf,
                filename: "#{download_filename}.pdf",
                type: "application/pdf",
                disposition: :attachment
    when "doc", "docx"
      docx = InvoiceDocx.new(@invoice).render
      send_data docx,
                filename: "#{download_filename}.docx",
                type: "application/vnd.openxmlformats-officedocument.wordprocessingml.document",
                disposition: :attachment
    else
      redirect_to root_path, alert: "Unsupported download format."
    end
  end

  private

  def set_invoice
    @invoice = current_user.business.invoices.find(params[:id])
  end

  def invoice_attributes
    permitted = params.require(:invoice).permit(
      :consignee_id,
      :invoice_date,
      :currency,
      :buyer_order_number,
      :buyer_order_date,
      :consignee_name,
      :consignee_address_line_1,
      :consignee_address_line_2,
      :consignee_city,
      :consignee_country,
      :notify_party_name,
      :notify_party_address_line_1,
      :notify_party_address_line_2,
      :notify_party_city,
      :notify_party_country,
      :pre_carriage_by,
      :country_of_origin,
      :mode_of_shipment,
      :payment_terms,
      :vessel_number,
      :port_of_loading,
      :port_of_discharge,
      :final_destination,
      :number_of_containers,
      invoice_containers_attributes: %i[id container_no],
      invoice_items_attributes: %i[id package_count packaging_kind goods_description hsn_code quantity_mt gross_quantity rate]
    )
    permitted.to_h
  end

  def save_invoice_with_number
    current_user.business.transaction do
      @invoice.invoice_number = current_user.business.generate_invoice_number!(@invoice.invoice_date.presence || Date.current) if @invoice.invoice_number.blank?
      @invoice.save!
    end

    true
  rescue ActiveRecord::RecordInvalid
    false
  end

  def download_filename
   (@invoice.invoice_number.to_s.parameterize.presence || "invoice").upcase
  end

  def load_consignees
    @consignees = current_user.business.consignees.order(:name, :city)
  end

  def apply_selected_consignee(consignee_id)
    return clear_selected_consignee if consignee_id.blank?

    consignee = @consignees.find_by(id: consignee_id)
    return @invoice.errors.add(:consignee, "is invalid") unless consignee

    consignee.apply_to(@invoice)
  end

  def clear_selected_consignee
    @invoice.consignee = nil
    @invoice.consignee_name = nil
    @invoice.consignee_address_line_1 = nil
    @invoice.consignee_address_line_2 = nil
    @invoice.consignee_city = nil
    @invoice.consignee_country = nil
    @invoice.notify_party_name = nil
    @invoice.notify_party_address_line_1 = nil
    @invoice.notify_party_address_line_2 = nil
    @invoice.notify_party_city = nil
    @invoice.notify_party_country = nil
  end

  def assign_invoice_attributes
    attributes = invoice_attributes
    consignee_id = attributes.delete("consignee_id")
    @invoice.assign_attributes(attributes)
    apply_selected_consignee(consignee_id)
  end
end
