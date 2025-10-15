class CreatePlayers < ActiveRecord::Migration[8.0]
  def change
    create_table :players do |t|
      t.string :token
      t.integer :bank_balance

      t.timestamps
    end
    add_index :players, :token, unique: true
  end
end
