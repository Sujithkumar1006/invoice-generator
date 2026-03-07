class CreateInvoices < ActiveRecord::Migration[7.2]
  def change
    create_table :invoices do |t|
      t.references :business, null: false, foreign_key: true
      t.references :user, null: false, foreign_key: true
      t.string :invoice_number
      t.date :invoice_date, null: false
      t.json :invoice_data, null: false, default: {}

      t.timestamps
    end

    add_index :invoices, :invoice_date
    add_index :invoices, :invoice_number
  end
end
