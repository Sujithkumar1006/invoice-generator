class CreateConsigneesAndLinkInvoices < ActiveRecord::Migration[7.2]
  class MigrationBusiness < ApplicationRecord
    self.table_name = "businesses"
  end

  class MigrationConsignee < ApplicationRecord
    self.table_name = "consignees"
  end

  class MigrationInvoice < ApplicationRecord
    self.table_name = "invoices"
  end

  def up
    create_table :consignees do |t|
      t.references :business, null: false, foreign_key: true
      t.string :name, null: false
      t.string :address_line_1, null: false
      t.string :address_line_2
      t.string :city, null: false
      t.string :country, null: false
      t.string :notify_party_name, null: false
      t.string :notify_party_address_line_1, null: false
      t.string :notify_party_address_line_2
      t.string :notify_party_city, null: false
      t.string :notify_party_country, null: false

      t.timestamps
    end

    add_reference :invoices, :consignee, foreign_key: true

    backfill_consignees
  end

  def down
    remove_reference :invoices, :consignee, foreign_key: true
    drop_table :consignees
  end

  private

  def backfill_consignees
    MigrationBusiness.find_each do |business|
      MigrationInvoice.where(business_id: business.id).find_each do |invoice|
        consignee = MigrationConsignee.find_or_create_by!(
          business_id: business.id,
          name: invoice.consignee_name,
          address_line_1: invoice.consignee_address_line_1,
          address_line_2: invoice.consignee_address_line_2,
          city: invoice.consignee_city,
          country: invoice.consignee_country,
          notify_party_name: invoice.notify_party_name,
          notify_party_address_line_1: invoice.notify_party_address_line_1,
          notify_party_address_line_2: invoice.notify_party_address_line_2,
          notify_party_city: invoice.notify_party_city,
          notify_party_country: invoice.notify_party_country
        )

        invoice.update_columns(consignee_id: consignee.id)
      end
    end
  end
end
