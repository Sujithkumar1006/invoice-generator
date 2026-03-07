class RemoveLutNumberFromInvoices < ActiveRecord::Migration[7.2]
  def change
    remove_column :invoices, :lut_number, :string, default: "", null: false
  end
end
