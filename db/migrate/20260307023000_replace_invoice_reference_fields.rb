class ReplaceInvoiceReferenceFields < ActiveRecord::Migration[7.2]
  def change
    add_column :invoices, :container_nos, :string, null: false, default: ""

    remove_column :invoices, :other_references, :string
    remove_column :invoices, :terms_of_delivery, :string
  end
end
