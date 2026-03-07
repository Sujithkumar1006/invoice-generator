class CreateBankDetailsAndMoveBusinessData < ActiveRecord::Migration[7.2]
  def change
    create_table :bank_details do |t|
      t.references :business, null: false, foreign_key: true, index: { unique: true }
      t.string :bank_name, null: false
      t.string :account_number, null: false
      t.string :ifsc_code, null: false
      t.string :branch, null: false
      t.string :swift_code, null: false

      t.timestamps
    end
  end
end
