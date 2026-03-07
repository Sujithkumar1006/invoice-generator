class AddGrossQuantityToInvoiceItems < ActiveRecord::Migration[7.2]
  def change
     add_column :invoice_items, :gross_quantity, :string
  end
end
