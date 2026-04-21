class MakeKbRecordUserRequired < ActiveRecord::Migration[8.1]
  def change
    change_column_null :kb_records, :user_id, false
  end
end