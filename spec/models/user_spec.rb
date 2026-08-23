require 'rails_helper'

RSpec.describe User do
  it 'is invalid without an email' do
    expect(User.new(email: nil, password: 'secret123')).not_to be_valid
  end

  it 'is invalid with a duplicate email' do
    User.create!(email: 'a@test.com', password: 'secret123')
    expect(User.new(email: 'a@test.com', password: 'secret123')).not_to be_valid
  end

  it 'is invalid with a negative balance' do
    expect(User.new(email: 'a@test.com', password: 'secret123', balance_cents: -1)).not_to be_valid
  end
end
