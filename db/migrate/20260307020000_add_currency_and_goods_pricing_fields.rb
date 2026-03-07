class AddCurrencyAndGoodsPricingFields < ActiveRecord::Migration[7.2]
  def change
    add_column :invoices, :currency, :string, null: false, default: "USD"

    change_table :invoice_items, bulk: true do |t|
      t.string :package_count, null: false, default: ""
      t.decimal :rate, precision: 12, scale: 2, null: false, default: 0
    end
  end
end
