class User < ApplicationRecord
  belongs_to :business
  has_many :invoices, dependent: :restrict_with_exception

  has_secure_password

  normalizes :email, with: ->(email) { email.strip.downcase }

  validates :email, presence: true, uniqueness: true
end
