class NormalizeInvoicesAndCreateInvoiceItems < ActiveRecord::Migration[7.2]
  def change
    change_table :invoices, bulk: true do |t|
      t.string :buyer_order_number, null: false, default: ""
      t.date :buyer_order_date, null: false, default: -> { "CURRENT_DATE" }
      t.string :other_references, null: false, default: ""
      t.string :consignee_name, null: false, default: ""
      t.string :consignee_address_line_1, null: false, default: ""
      t.string :consignee_address_line_2, null: false, default: ""
      t.string :consignee_city, null: false, default: ""
      t.string :consignee_country, null: false, default: ""
      t.string :notify_party_name, null: false, default: ""
      t.string :notify_party_address_line_1, null: false, default: ""
      t.string :notify_party_address_line_2, null: false, default: ""
      t.string :notify_party_city, null: false, default: ""
      t.string :notify_party_country, null: false, default: ""
      t.string :pre_carriage_by, null: false, default: ""
      t.string :country_of_origin, null: false, default: ""
      t.string :terms_of_delivery, null: false, default: ""
      t.string :mode_of_shipment, null: false, default: ""
      t.string :payment_terms, null: false, default: ""
      t.string :vessel_number, null: false, default: ""
      t.string :port_of_loading, null: false, default: ""
      t.string :port_of_discharge, null: false, default: ""
      t.string :final_destination, null: false, default: ""
      t.string :number_of_containers, null: false, default: ""
    end

    create_table :invoice_items do |t|
      t.references :invoice, null: false, foreign_key: true
      t.string :packaging_kind, null: false
      t.text :goods_description, null: false
      t.string :hsn_code, null: false
      t.string :quantity_mt, null: false

      t.timestamps
    end

    remove_column :invoices, :invoice_data, :json
  end
end
