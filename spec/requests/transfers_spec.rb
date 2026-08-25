require 'rails_helper'

RSpec.describe 'Transfers' do
  let(:from_user) { create(:user, balance_cents: 10_000) }
  let(:to_user)   { create(:user) }
  let(:headers)   { { 'Authorization' => "Bearer #{JsonWebToken.encode(user_id: from_user.id)}" } }

  it 'transfers funds and returns 201' do
    post '/api/v1/transfer', params: { to_user_id: to_user.id, amount_cents: 2_500 }, headers: headers
    expect(response).to have_http_status(:created)
    expect(from_user.reload.balance_cents).to eq(7_500)
    expect(to_user.reload.balance_cents).to eq(2_500)
  end

  it 'returns 404 for a nonexistent target user' do
    post '/api/v1/transfer', params: { to_user_id: 999_999, amount_cents: 100 }, headers: headers
    expect(response).to have_http_status(:not_found)
  end

  it 'rejects a self-transfer with 422' do
    post '/api/v1/transfer', params: { to_user_id: from_user.id, amount_cents: 100 }, headers: headers

    expect(response).to have_http_status(:unprocessable_entity)
    expect(JSON.parse(response.body)['error']).to match(/different from the sender/)
    expect(from_user.reload.balance_cents).to eq(10_000)
  end

  it 'returns 422 and moves nothing when funds are insufficient' do
    post '/api/v1/transfer', params: { to_user_id: to_user.id, amount_cents: 999_999 }, headers: headers

    expect(response).to have_http_status(:unprocessable_entity)
    expect(from_user.reload.balance_cents).to eq(10_000)
    expect(to_user.reload.balance_cents).to eq(0)
    expect(Transaction.count).to eq(0)
  end
end
