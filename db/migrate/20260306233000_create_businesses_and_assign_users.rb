class CreateBusinessesAndAssignUsers < ActiveRecord::Migration[7.2]
  def change
    create_table :businesses do |t|
      t.string :name, null: false
      t.string :address_line_1, null: false
      t.string :address_line_2
      t.string :city, null: false
      t.string :state, null: false
      t.string :pincode, null: false
      t.string :country, null: false
      t.string :gst_number, null: false
      t.string :iec_number, null: false
      t.string :invoice_business_code, null: false
      t.string :invoice_series_code, null: false
      t.integer :next_invoice_sequence, null: false, default: 1

      t.timestamps
    end

    add_reference :users, :business, null: false, foreign_key: true
  end
end
