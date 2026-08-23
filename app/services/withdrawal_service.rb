class WithdrawalService
  def initialize(user:, amount_cents:)
    @user = user
    @amount_cents = amount_cents
  end

  def call
    ActiveRecord::Base.transaction do
      user.lock!
      transaction = Transaction.create!(from_user: user, transaction_type: 'withdrawal', amount_cents: amount_cents)
      raise InsufficientFundsError if user.balance_cents < transaction.amount_cents

      user.decrement!(:balance_cents, transaction.amount_cents)
      transaction
    end
  end

  private

  attr_reader :user, :amount_cents
end
