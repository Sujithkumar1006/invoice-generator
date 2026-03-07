class Consignee < ApplicationRecord
  belongs_to :business
  has_many :invoices, dependent: :restrict_with_exception

  validates :name, :address_line_1, :city, :country, presence: true
  validates :notify_party_name, :notify_party_address_line_1, :notify_party_city, :notify_party_country, presence: true

  def display_name
    [ name, city, country ].reject(&:blank?).join(" - ")
  end

  def apply_to(invoice)
    invoice.consignee = self
    invoice.consignee_name = name
    invoice.consignee_address_line_1 = address_line_1
    invoice.consignee_address_line_2 = address_line_2.to_s
    invoice.consignee_city = city
    invoice.consignee_country = country
    invoice.notify_party_name = notify_party_name
    invoice.notify_party_address_line_1 = notify_party_address_line_1
    invoice.notify_party_address_line_2 = notify_party_address_line_2.to_s
    invoice.notify_party_city = notify_party_city
    invoice.notify_party_country = notify_party_country
    invoice
  end
end
