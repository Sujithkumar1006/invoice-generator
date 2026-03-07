class Invoice < ApplicationRecord
  CURRENCIES = {
    "USD" => "US Dollar",
    "INR" => "Indian Rupee",
    "EUR" => "Euro",
    "GBP" => "British Pound"
  }.freeze

  belongs_to :business
  belongs_to :consignee, optional: true
  belongs_to :user
  has_many :invoice_containers, dependent: :destroy
  has_many :invoice_items, dependent: :destroy
  accepts_nested_attributes_for :invoice_containers, reject_if: :blank_invoice_container?
  accepts_nested_attributes_for :invoice_items, reject_if: :blank_invoice_item?

  validates :consignee, presence: true
  validates :invoice_number, uniqueness: { scope: :business_id }, allow_blank: true
  validates :currency, inclusion: { in: CURRENCIES.keys }, allow_blank: true

  def invoice_containers_for_form
    invoice_containers.any? ? invoice_containers : [ invoice_containers.build ]
  end

  def invoice_items_for_form
    invoice_items.any? ? invoice_items : [ invoice_items.build ]
  end

  def total_amount
    invoice_items.sum(&:amount)
  end

  private

  def blank_invoice_container?(attributes)
    attributes["container_no"].blank?
  end

  def blank_invoice_item?(attributes)
    %w[package_count packaging_kind goods_description hsn_code quantity_mt gross_quantity rate].all? do |key|
      attributes[key].blank?
    end
  end
end
