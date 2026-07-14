class CreateSources < ActiveRecord::Migration[8.1]
  def change
    create_table :sources do |t|
      t.string :name, null: false
      t.string :slug, null: false, index: { unique: true }
      t.string :kind, null: false
      t.string :adapter, null: false
      t.string :health_url
      t.string :stats_url
      t.boolean :enabled, null: false, default: true

      t.timestamps
    end
  end
end
