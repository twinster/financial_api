class DepositService
  def initialize(user:, amount_cents:)
    @user = user
    @amount_cents = amount_cents
  end

  def call
    ActiveRecord::Base.transaction do
      user.lock!
      transaction = Transaction.create!(to_user: user, transaction_type: 'deposit', amount_cents: amount_cents)
      user.increment!(:balance_cents, transaction.amount_cents)
      transaction
    end
  end

  private

  attr_reader :user, :amount_cents
end
