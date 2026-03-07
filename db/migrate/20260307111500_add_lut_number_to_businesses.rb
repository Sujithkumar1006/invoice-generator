class AddLutNumberToBusinesses < ActiveRecord::Migration[7.2]
  def up
    add_column :businesses, :lut_number, :string, default: "", null: false

    execute <<~SQL
      UPDATE businesses
      SET lut_number = COALESCE(
        (
          SELECT invoices.lut_number
          FROM invoices
          WHERE invoices.business_id = businesses.id
            AND invoices.lut_number <> ''
          ORDER BY invoices.created_at DESC
          LIMIT 1
        ),
        ''
      )
    SQL
  end

  def down
    remove_column :businesses, :lut_number
  end
end
