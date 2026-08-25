require 'rails_helper'

RSpec.describe DepositService do
  let(:user) { create(:user, balance_cents: 0) }

  it 'increments balance and records the transaction' do
    described_class.new(user: user, amount_cents: 5_000).call
    expect(user.reload.balance_cents).to eq(5_000)
    expect(Transaction.last.transaction_type).to eq('deposit')
  end

  it 'adds to an existing balance rather than replacing it' do
    user.update!(balance_cents: 2_000)
    described_class.new(user: user, amount_cents: 500).call
    expect(user.reload.balance_cents).to eq(2_500)
  end

  it 'rejects a non-positive amount and leaves balance untouched' do
    expect { described_class.new(user: user, amount_cents: 0).call }
      .to raise_error(ActiveRecord::RecordInvalid)
    expect(user.reload.balance_cents).to eq(0)
  end

  it 'records no ledger entry when the deposit is rejected' do
    expect { described_class.new(user: user, amount_cents: -5_000).call }
      .to raise_error(ActiveRecord::RecordInvalid)
    expect(Transaction.count).to eq(0)
  end
end
