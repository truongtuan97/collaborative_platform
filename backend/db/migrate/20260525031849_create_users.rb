class CreateUsers < ActiveRecord::Migration[8.1]
  def change
    create_table :users do |t|
      t.string :email, null: false
      t.string :password_digest, null: false
      t.string :first_name
      t.string :last_name
      t.string :avatar_url
      t.datetime :email_verified_at
      t.datetime :last_login_at
      t.integer :status, default: 0  # 0: active, 1: inactive, 2: suspended

      t.timestamps
    end

    add_index :users, :email, unique: true
    add_index :users, :status
    add_index :users, :created_at
  end
end
