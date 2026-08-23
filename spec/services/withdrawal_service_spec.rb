require 'rails_helper'

RSpec.describe WithdrawalService do
  let(:user) { User.create!(email: 'a@test.com', password: 'secret123', balance_cents: 10_000) }

  it 'decrements balance and records the transaction' do
    described_class.new(user: user, amount_cents: 4_000).call
    expect(user.reload.balance_cents).to eq(6_000)
    expect(Transaction.last.transaction_type).to eq('withdrawal')
  end

  it 'raises InsufficientFundsError and leaves balance untouched' do
    expect { described_class.new(user: user, amount_cents: 15_000).call }.to raise_error(InsufficientFundsError)
    expect(user.reload.balance_cents).to eq(10_000)
  end

  it 'records no ledger entry when the withdrawal is rejected' do
    expect { described_class.new(user: user, amount_cents: 15_000).call }.to raise_error(InsufficientFundsError)
    expect(Transaction.count).to eq(0)
  end
end
