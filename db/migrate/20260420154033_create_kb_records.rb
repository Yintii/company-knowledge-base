class CreateKbRecords < ActiveRecord::Migration[8.1]
  def change
    create_table :kb_records do |t|
      t.string :name

      t.timestamps
    end
  end
end
