class AddNameAndCpfToUsers < ActiveRecord::Migration[8.1]
  def change
    add_column :users, :full_name, :string, null: false
    add_column :users, :cpf, :string, null: false
    add_index :users, :cpf, unique: true
  end
end
