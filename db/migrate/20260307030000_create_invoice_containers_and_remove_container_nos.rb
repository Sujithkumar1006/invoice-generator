class CreateInvoiceContainersAndRemoveContainerNos < ActiveRecord::Migration[7.2]
  def change
    create_table :invoice_containers do |t|
      t.references :invoice, null: false, foreign_key: true
      t.string :container_no, null: false

      t.timestamps
    end

    remove_column :invoices, :container_nos, :string
  end
end
