require 'rails_helper'

RSpec.describe Transaction do
  it 'is valid as a deposit to a user' do
    expect(build(:transaction)).to be_valid
  end

  it 'is invalid without a positive amount' do
    expect(build(:transaction, amount_cents: 0)).not_to be_valid
  end

  it 'requires to_user for a deposit' do
    expect(build(:transaction, to_user: nil)).not_to be_valid
  end

  it 'requires from_user for a withdrawal' do
    expect(build(:transaction, :withdrawal, from_user: nil)).not_to be_valid
  end

  it 'requires both from_user and to_user for a transfer' do
    expect(build(:transaction, :transfer, to_user: nil)).not_to be_valid
    expect(build(:transaction, :transfer, from_user: nil)).not_to be_valid
  end
end
