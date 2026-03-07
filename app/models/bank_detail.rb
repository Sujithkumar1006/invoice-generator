class BankDetail < ApplicationRecord
  belongs_to :business

  validates :bank_name, :account_number, :ifsc_code, :branch, :swift_code, presence: true
end
