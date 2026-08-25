FactoryBot.define do
  factory :transaction do
    transaction_type { 'deposit' }
    amount_cents { 1_000 }
    to_user factory: :user

    trait :withdrawal do
      transaction_type { 'withdrawal' }
      to_user { nil }
      from_user factory: :user
    end

    trait :transfer do
      transaction_type { 'transfer' }
      from_user factory: :user
    end
  end
end
