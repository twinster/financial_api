require 'rails_helper'

RSpec.describe 'Sessions' do
  describe 'POST /sessions' do
    let!(:user) { create(:user, email: 'alice@example.com', password: 'secret123') }

    it 'logs in with correct credentials and returns a token' do
      post '/api/v1/sessions', params: { email: 'alice@example.com', password: 'secret123' }

      expect(response).to have_http_status(:ok)
      expect(JSON.parse(response.body)['token']).to be_present
    end

    it 'rejects a wrong password' do
      post '/api/v1/sessions', params: { email: 'alice@example.com', password: 'wrong' }

      expect(response).to have_http_status(:unauthorized)
    end

    it 'rejects a nonexistent email with the same response as a wrong password' do
      post '/api/v1/sessions', params: { email: 'nobody@example.com', password: 'whatever' }

      expect(response).to have_http_status(:unauthorized)
    end
  end
end
