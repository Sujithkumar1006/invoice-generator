class InvoiceItem < ApplicationRecord
  belongs_to :invoice

  validates :rate, numericality: { greater_than_or_equal_to: 0 }, allow_blank: true

  def amount
    quantity_value * BigDecimal(rate.to_s)
  end

  private

  def quantity_value
    BigDecimal(quantity_mt.to_s)
  rescue ArgumentError
    BigDecimal("0")
  end
end
