class Business < ApplicationRecord
  has_many :consignees, dependent: :restrict_with_exception
  has_many :invoices, dependent: :restrict_with_exception
  has_many :users, dependent: :restrict_with_exception
  has_one :bank_detail, dependent: :destroy
  accepts_nested_attributes_for :bank_detail

  validates :name, :address_line_1, :city, :state, :pincode, :country, presence: true
  validates :gst_number, :iec_number, presence: true
  validates :invoice_business_code, :invoice_series_code, presence: true
  validates :next_invoice_sequence, numericality: { only_integer: true, greater_than: 0 }

  def generate_invoice_number!(invoice_date)
    with_lock do
      number = format(
        "%<business>s-%<series>s-%<sequence>02d/%<financial_year>s",
        business: invoice_business_code,
        series: invoice_series_code,
        sequence: next_invoice_sequence,
        financial_year: financial_year_for(invoice_date)
      )

      increment!(:next_invoice_sequence)
      number
    end
  end

  private

  def financial_year_for(invoice_date)
    date = invoice_date.to_date
    start_year = date.month >= 4 ? date.year : date.year - 1
    end_year = start_year + 1

    format("%<start>02d-%<finish>02d", start: start_year % 100, finish: end_year % 100)
  end
end
