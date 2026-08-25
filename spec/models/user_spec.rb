require 'rails_helper'

RSpec.describe User do
  it 'is invalid without an email' do
    expect(build(:user, email: nil)).not_to be_valid
  end

  it 'is invalid with a duplicate email' do
    create(:user, email: 'a@test.com')
    expect(build(:user, email: 'a@test.com')).not_to be_valid
  end
end
