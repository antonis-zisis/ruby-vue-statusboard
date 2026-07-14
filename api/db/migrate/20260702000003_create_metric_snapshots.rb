class CreateMetricSnapshots < ActiveRecord::Migration[8.1]
  def change
    create_table :metric_snapshots do |t|
      t.references :source, null: false, foreign_key: true
      t.string :metric, null: false
      t.decimal :value, null: false
      t.datetime :captured_at, null: false

      t.timestamps
    end

    add_index :metric_snapshots, [ :source_id, :metric, :captured_at ]
  end
end
