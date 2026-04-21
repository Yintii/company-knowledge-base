class AddUserToKbRecords < ActiveRecord::Migration[8.1]
  def change
    add_reference :kb_records, :user, null: true, foreign_key: true
  end
end
