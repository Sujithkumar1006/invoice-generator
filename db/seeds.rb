InvoiceItem.delete_all
InvoiceContainer.delete_all
Invoice.delete_all
Consignee.delete_all
User.delete_all
BankDetail.delete_all
Business.delete_all

seed_email = ENV.fetch("SEED_USER_EMAIL", "admin@example.com")
seed_password = ENV.fetch("SEED_USER_PASSWORD", "change-me-123")

business = Business.create!(
  name: "Dummy Business",
  address_line_1: "Add address line 1",
  address_line_2: "",
  city: "Add city",
  state: "Add state",
  pincode: "000000",
  country: "India",
  gst_number: "ADD-GST-NUMBER",
  iec_number: "ADD-IEC-NUMBER",
  invoice_business_code: "DUM",
  invoice_series_code: "EX",
  lut_number: "",
  next_invoice_sequence: 1
)

business.create_bank_detail!(
  bank_name: "Add bank name",
  account_number: "Add account number",
  ifsc_code: "Add IFSC code",
  branch: "Add branch",
  swift_code: "Add SWIFT code"
)

User.create!(
  email: seed_email,
  password: seed_password,
  password_confirmation: seed_password,
  business: business
)
