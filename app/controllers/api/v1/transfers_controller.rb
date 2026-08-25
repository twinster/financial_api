module Api
  module V1
    class TransfersController < BaseController
      def create
        to_user_id, amount_cents = params.expect(:to_user_id, :amount_cents)
        to_user = User.find(to_user_id)
        transaction = TransferService.new(from_user: current_user, to_user: to_user, amount_cents: amount_cents).call
        render json: transaction, serializer: TransactionSerializer, status: :created
      end
    end
  end
end
