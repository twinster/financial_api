class CreateTransactions < ActiveRecord::Migration[8.0]
  def change
    create_table :transactions do |t|
      t.references :from_user, foreign_key: { to_table: :users }
      t.references :to_user,   foreign_key: { to_table: :users }
      t.string :transaction_type, null: false
      t.bigint :amount_cents,     null: false
      t.timestamps
    end

    add_index :transactions, :transaction_type

    add_check_constraint :transactions, 'amount_cents > 0',
                         name: 'transactions_amount_cents_positive'
    add_check_constraint :transactions, 'from_user_id IS DISTINCT FROM to_user_id',
                         name: 'transactions_users_distinct'
    add_check_constraint :transactions, "transaction_type IN ('deposit', 'withdrawal', 'transfer')",
                         name: 'transactions_transaction_type_known'
  end
end
