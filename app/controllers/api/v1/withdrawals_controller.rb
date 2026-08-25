module Api
  module V1
    class WithdrawalsController < BaseController
      def create
        transaction = WithdrawalService.new(user: current_user, amount_cents: params.expect(:amount_cents)).call
        render json: transaction, serializer: TransactionSerializer, status: :created
      end
    end
  end
end
