class AddTypeToKbRecords < ActiveRecord::Migration[8.1]
  def change
    add_column :kb_records, :kb_type, :string
  end
end
