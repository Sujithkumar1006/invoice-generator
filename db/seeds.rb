InvoiceItem.delete_all
Invoice.delete_all
User.delete_all
BankDetail.delete_all
Business.delete_all

business = Business.create!(
  name: "Shanthi Coir Substrate",
  address_line_1: "149, Kavu N Dam Palayam",
  address_line_2: "Morattupalayam (PO)",
  city: "Tiruppur",
  state: "Tamil Nadu",
  pincode: "638752",
  country: "India",
  gst_number: "33DGAPPTTA4KLZU",
  iec_number: "DGAPPTTA4K",
  invoice_business_code: "SCS",
  invoice_series_code: "EX",
  lut_number: "LUT-2025-26-001",
  next_invoice_sequence: 4
)

business.create_bank_detail!(
  bank_name: "Axis Bank",
  account_number: "920020013404810",
  ifsc_code: "UTIB000390T",
  branch: "Perumanallur",
  swift_code: "AXISINBB210"
)

User.create!(
  email: "test@gmail.com",
  password: "password123",
  password_confirmation: "password123",
  business: business
)

business.invoices.create!(
  user: User.first,
  invoice_number: "SCS-EX-03/25-26",
  invoice_date: Date.new(2026, 3, 6),
  currency: "USD",
  buyer_order_number: "2541",
  buyer_order_date: Date.new(2026, 3, 5),
  consignee_name: "AVIEKO Trading GmbH",
  consignee_address_line_1: "Vordere Zollamtsstrasse 1",
  consignee_address_line_2: "A-1030",
  consignee_city: "Vienna",
  consignee_country: "Austria",
  notify_party_name: "LGA Transport and Warehousing B.V",
  notify_party_address_line_1: "2678 AG",
  notify_party_address_line_2: "De Lier",
  notify_party_city: "Rotterdam",
  notify_party_country: "Netherlands",
  pre_carriage_by: "SEA",
  country_of_origin: "India",
  mode_of_shipment: "SEA",
  payment_terms: "90% against scan copy / 10% after arrival",
  vessel_number: "HE YUAN SHUN 89",
  port_of_loading: "Tuticorin",
  port_of_discharge: "Rotterdam",
  final_destination: "Netherlands",
  number_of_containers: "1",
  invoice_containers_attributes: [
    { container_no: "MSKU1234567" }
  ],
  invoice_items_attributes: [
    {
      package_count: "40",
      packaging_kind: "Bales",
      goods_description: "Coir substrate export consignment",
      hsn_code: "53050040",
      quantity_mt: "19.50",
      rate: 125.75
    }
  ]
)
