module Api
  module V1
    class UserWithBalanceSerializer < UserSerializer
      attributes :balance_cents
    end
  end
end
