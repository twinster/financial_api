module Api
  module V1
    class TransactionSerializer < ActiveModel::Serializer
      attributes :id, :transaction_type, :amount_cents, :from_user_id, :to_user_id, :created_at
    end
  end
end
