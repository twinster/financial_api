class DepositsController < ApplicationController
  def create
    transaction = DepositService.new(user: current_user, amount_cents: params[:amount_cents]).call
    render_transaction(transaction)
  end
end
