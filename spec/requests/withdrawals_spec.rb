require 'rails_helper'

RSpec.describe 'Withdrawals' do
  let(:user) { User.create!(email: 'a@test.com', password: 'secret123', balance_cents: 1_000) }
  let(:headers) { { 'Authorization' => "Bearer #{JsonWebToken.encode(user_id: user.id)}" } }

  it 'returns 422 on insufficient funds' do
    post '/withdrawal', params: { amount_cents: 5_000 }, headers: headers
    expect(response).to have_http_status(:unprocessable_entity)
  end
end
