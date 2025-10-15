class CreateRolls < ActiveRecord::Migration[8.0]
  def change
    create_table :rolls do |t|
      t.references :game, null: false, foreign_key: true
      t.string :result
      t.integer :reward
      t.boolean :winning

      t.timestamps
    end
  end
end
