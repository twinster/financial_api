require 'rails_helper'

RSpec.describe 'Users' do
  describe 'POST /users' do
    it 'creates a user and returns a token' do
      post '/users', params: { email: 'alice@example.com', password: 'secret123' }

      expect(response).to have_http_status(:created)
      body = JSON.parse(response.body)
      expect(body['email']).to eq('alice@example.com')
      expect(body['token']).to be_present
    end

    it 'returns 422 for a duplicate email' do
      User.create!(email: 'alice@example.com', password: 'secret123')

      post '/users', params: { email: 'alice@example.com', password: 'secret123' }

      expect(response).to have_http_status(:unprocessable_entity)
    end
  end

  describe 'GET /users/:id' do
    let(:user) { User.create!(email: 'alice@example.com', password: 'secret123', balance_cents: 500) }
    let(:headers) { { 'Authorization' => "Bearer #{JsonWebToken.encode(user_id: user.id)}" } }

    it 'returns the balance when authenticated' do
      get "/users/#{user.id}", headers: headers

      expect(response).to have_http_status(:ok)
      expect(JSON.parse(response.body)['balance_cents']).to eq(500)
    end

    it "returns 403 when requesting another user's balance" do
      other = User.create!(email: 'bob@example.com', password: 'secret123', balance_cents: 999)

      get "/users/#{other.id}", headers: headers

      expect(response).to have_http_status(:forbidden)
      expect(response.body).not_to include('999')
    end

    it 'returns 404 for a user that does not exist' do
      get '/users/999999', headers: headers

      expect(response).to have_http_status(:not_found)
    end

    it 'returns 401 without a token' do
      get "/users/#{user.id}"

      expect(response).to have_http_status(:unauthorized)
    end
  end
end
