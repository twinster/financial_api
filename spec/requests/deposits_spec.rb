require 'rails_helper'

RSpec.describe 'Deposits' do
  let(:user) { create(:user) }
  let(:token) { JsonWebToken.encode(user_id: user.id) }
  let(:headers) { { 'Authorization' => "Bearer #{token}" } }

  it 'deposits funds and returns 201' do
    post '/api/v1/deposit', params: { amount_cents: 5_000 }, headers: headers
    expect(response).to have_http_status(:created)
    expect(user.reload.balance_cents).to eq(5_000)
  end

  it 'returns 401 without a token' do
    post '/api/v1/deposit', params: { amount_cents: 5_000 }
    expect(response).to have_http_status(:unauthorized)
  end

  it 'rejects a fractional amount instead of truncating it' do
    post '/api/v1/deposit', params: { amount_cents: '100.75' }, headers: headers

    expect(response).to have_http_status(:unprocessable_entity)
    expect(user.reload.balance_cents).to eq(0)
  end

  it 'rejects a negative amount' do
    post '/api/v1/deposit', params: { amount_cents: -5_000 }, headers: headers

    expect(response).to have_http_status(:unprocessable_entity)
    expect(user.reload.balance_cents).to eq(0)
  end

  it 'returns 400 when amount_cents is missing' do
    post '/api/v1/deposit', params: {}, headers: headers

    expect(response).to have_http_status(:bad_request)
    expect(JSON.parse(response.body)['error']).to match(/amount_cents/)
    expect(user.reload.balance_cents).to eq(0)
  end
end
