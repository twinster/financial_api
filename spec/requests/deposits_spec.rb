require 'rails_helper'

RSpec.describe 'Deposits' do
  let(:user) { User.create!(email: 'a@test.com', password: 'secret123') }
  let(:token) { JsonWebToken.encode(user_id: user.id) }
  let(:headers) { { 'Authorization' => "Bearer #{token}" } }

  it 'deposits funds and returns 201' do
    post '/deposit', params: { amount_cents: 5_000 }, headers: headers
    expect(response).to have_http_status(:created)
    expect(user.reload.balance_cents).to eq(5_000)
  end

  it 'returns 401 without a token' do
    post '/deposit', params: { amount_cents: 5_000 }
    expect(response).to have_http_status(:unauthorized)
  end

  it 'rejects a fractional amount instead of truncating it' do
    post '/deposit', params: { amount_cents: '100.75' }, headers: headers

    expect(response).to have_http_status(:unprocessable_entity)
    expect(user.reload.balance_cents).to eq(0)
  end

  it 'rejects a negative amount' do
    post '/deposit', params: { amount_cents: -5_000 }, headers: headers

    expect(response).to have_http_status(:unprocessable_entity)
    expect(user.reload.balance_cents).to eq(0)
  end
end
