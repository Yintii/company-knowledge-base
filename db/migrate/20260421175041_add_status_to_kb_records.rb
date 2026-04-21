class AddStatusToKbRecords < ActiveRecord::Migration[8.1]
  def change
    add_column :kb_records, :status, :string
  end
end