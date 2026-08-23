class TransfersController < ApplicationController
  def create
    to_user = User.find(params.require(:to_user_id))
    transaction = TransferService.new(from_user: current_user, to_user: to_user, amount_cents: params[:amount_cents]).call
    render_transaction(transaction)
  end
end
