require 'rails_helper'

RSpec.describe 'Withdrawals' do
  let(:user) { create(:user, balance_cents: 1_000) }
  let(:headers) { { 'Authorization' => "Bearer #{JsonWebToken.encode(user_id: user.id)}" } }

  it 'returns 422 on insufficient funds' do
    post '/api/v1/withdrawal', params: { amount_cents: 5_000 }, headers: headers
    expect(response).to have_http_status(:unprocessable_entity)
  end

  it 'returns 400 when amount_cents is missing' do
    post '/api/v1/withdrawal', params: {}, headers: headers

    expect(response).to have_http_status(:bad_request)
    expect(JSON.parse(response.body)['error']).to match(/amount_cents/)
    expect(user.reload.balance_cents).to eq(1_000)
  end
end
