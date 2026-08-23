require 'rails_helper'

RSpec.describe TransferService do
  let(:from_user) { User.create!(email: 'from@test.com', password: 'secret123', balance_cents: 10_000) }
  let(:to_user)   { User.create!(email: 'to@test.com', password: 'secret123', balance_cents: 0) }

  it 'moves funds atomically' do
    described_class.new(from_user: from_user, to_user: to_user, amount_cents: 3_000).call
    expect(from_user.reload.balance_cents).to eq(7_000)
    expect(to_user.reload.balance_cents).to eq(3_000)
  end

  it 'raises InsufficientFundsError and leaves both balances untouched' do
    expect { described_class.new(from_user: from_user, to_user: to_user, amount_cents: 99_999).call }
      .to raise_error(InsufficientFundsError)
    expect(from_user.reload.balance_cents).to eq(10_000)
    expect(to_user.reload.balance_cents).to eq(0)
  end

  it 'rejects a self-transfer' do
    expect { described_class.new(from_user: from_user, to_user: from_user, amount_cents: 100).call }
      .to raise_error(ActiveRecord::RecordInvalid, /different from the sender/)
    expect(from_user.reload.balance_cents).to eq(10_000)
  end
end
