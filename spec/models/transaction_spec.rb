require 'rails_helper'

RSpec.describe Transaction do
  let(:user) { User.create!(email: 'a@test.com', password: 'secret123') }

  it 'is invalid without a positive amount' do
    expect(Transaction.new(transaction_type: 'deposit', to_user: user, amount_cents: 0)).not_to be_valid
  end

  it 'requires to_user for a deposit' do
    expect(Transaction.new(transaction_type: 'deposit', amount_cents: 100)).not_to be_valid
  end

  it 'requires from_user for a withdrawal' do
    expect(Transaction.new(transaction_type: 'withdrawal', amount_cents: 100)).not_to be_valid
  end

  it 'requires both from_user and to_user for a transfer' do
    user = User.create!(email: 'a@test.com', password: 'secret123')
    expect(Transaction.new(transaction_type: 'transfer', from_user: user, amount_cents: 100)).not_to be_valid
    expect(Transaction.new(transaction_type: 'transfer', to_user: user, amount_cents: 100)).not_to be_valid
  end
end

