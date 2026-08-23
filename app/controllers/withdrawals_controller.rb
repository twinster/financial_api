class WithdrawalsController < ApplicationController
  def create
    transaction = WithdrawalService.new(user: current_user, amount_cents: params[:amount_cents]).call
    render_transaction(transaction)
  end
end
