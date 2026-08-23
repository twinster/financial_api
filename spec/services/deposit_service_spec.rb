require 'rails_helper'

RSpec.describe DepositService do
  it 'increments balance and records the transaction' do
    user = User.create!(email: 'a@test.com', password: 'secret123', balance_cents: 0)
    described_class.new(user: user, amount_cents: 5_000).call
    expect(user.reload.balance_cents).to eq(5_000)
    expect(Transaction.last.transaction_type).to eq('deposit')
  end
end
