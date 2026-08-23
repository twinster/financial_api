require 'rails_helper'

RSpec.describe 'Transfers' do
  let(:from_user) { User.create!(email: 'from@test.com', password: 'secret123', balance_cents: 10_000) }
  let(:to_user)   { User.create!(email: 'to@test.com', password: 'secret123') }
  let(:headers)   { { 'Authorization' => "Bearer #{JsonWebToken.encode(user_id: from_user.id)}" } }

  it 'transfers funds and returns 201' do
    post '/transfer', params: { to_user_id: to_user.id, amount_cents: 2_500 }, headers: headers
    expect(response).to have_http_status(:created)
    expect(from_user.reload.balance_cents).to eq(7_500)
    expect(to_user.reload.balance_cents).to eq(2_500)
  end

  it 'returns 404 for a nonexistent target user' do
    post '/transfer', params: { to_user_id: 999_999, amount_cents: 100 }, headers: headers
    expect(response).to have_http_status(:not_found)
  end

  it 'rejects a self-transfer with 422' do
    post '/transfer', params: { to_user_id: from_user.id, amount_cents: 100 }, headers: headers

    expect(response).to have_http_status(:unprocessable_entity)
    expect(JSON.parse(response.body)['error']).to match(/different from the sender/)
    expect(from_user.reload.balance_cents).to eq(10_000)
  end

  it 'returns 422 and moves nothing when funds are insufficient' do
    post '/transfer', params: { to_user_id: to_user.id, amount_cents: 999_999 }, headers: headers

    expect(response).to have_http_status(:unprocessable_entity)
    expect(from_user.reload.balance_cents).to eq(10_000)
    expect(to_user.reload.balance_cents).to eq(0)
    expect(Transaction.count).to eq(0)
  end
end
