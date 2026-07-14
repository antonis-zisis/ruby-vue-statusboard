class CreateHealthChecks < ActiveRecord::Migration[8.1]
  def change
    create_table :health_checks do |t|
      t.references :source, null: false, foreign_key: true
      t.boolean :up, null: false
      t.integer :http_status
      t.integer :response_time_ms
      t.datetime :checked_at, null: false

      t.timestamps
    end

    add_index :health_checks, [ :source_id, :checked_at ]
  end
end
